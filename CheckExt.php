<?php

class CheckExt
{
    //需要过滤的，mcrypt已经废弃使用openssl代替
    private $fileter = ['[PHP Modules]', '[Zend Modules]'];

    //线上服务器安装的php7.0扩展
    private $onlineExt70 = 'bcmath,Core,ctype,curl,date,dom,exif,filter,ftp,gd,gettext,hash,iconv,imagick,intl,json,libxml,mbstring,mcrypt,memcache,memcached,mysqli,mysqlnd,openssl,pcntl,pcre,PDO,pdo_mysql,pdo_sqlite,phalcon,Phar,posix,redis,Reflection,session,shmop,SimpleXML,soap,sockets,SPL,sqlite3,standard,sysvsem,tokenizer,xml,xmlreader,xmlrpc,xmlwriter,xsl,OPcache,zip,zlib';

    //容器可以快速安装的php7.0扩展
    private $dockerQuickInstallExt70 = 'bcmath,bz2,calendar,ctype,curl,dba,dom,enchant,exif,fileinfo,filter,ftp,gd,gettext,gmp,hash,iconv,imap,interbase,intl,json,ldap,mbstring,mcrypt,mysqli,oci8,odbc,opcache,pcntl,pdo,pdo_dblib,pdo_firebird,pdo_mysql,pdo_oci,pdo_odbc,pdo_pgsql,pdo_sqlite,pgsql,phar,posix,pspell,readline,recode,reflection,session,shmop,simplexml,snmp,soap,sockets,spl,standard,sysvmsg,sysvsem,sysvshm,tidy,tokenizer,wddx,xml,xmlreader,xmlrpc,xmlwriter,xsl,zip';

    //容器已经安装的php7.0扩展
    private $dockerInstalledLocalExt70 = '';

    //线上服务器安装的php8.4扩展
    private $onlineExt84 = 'bcmath,Core,ctype,curl,date,dom,exif,fileinfo,filter,ftp,gd,gettext,hash,iconv,imagick,intl,json,libxml,mbstring,mcrypt,memcache,memcached,mysqli,mysqlnd,openssl,pcntl,pcre,PDO,pdo_mysql,pdo_sqlite,phalcon,Phar,posix,random,redis,Reflection,session,shmop,SimpleXML,soap,sockets,SPL,sqlite3,standard,sysvsem,sysvshm,tokenizer,xml,xmlreader,xmlwriter,xsl,OPcache,zip,zlib,xdebug';

    //容器可以快速安装的php8.4扩展
    private $dockerQuickInstallExt84 = 'bcmath,bz2,calendar,ctype,curl,dba,dl_test,dom,enchant,exif,ffi,fileinfo,filter,ftp,gd,gettext,gmp,hash,iconv,intl,json,ldap,mbstring,mysqli,odbc,opcache,pcntl,pdo,pdo_dblib,pdo_firebird,pdo_mysql,pdo_odbc,pdo_pgsql,pdo_sqlite,pgsql,phar,posix,random,readline,reflection,session,shmop,simplexml,snmp,soap,sockets,sodium,spl,standard,sysvmsg,sysvsem,sysvshm,tidy,tokenizer,xml,xmlreader,xmlwriter,xsl,zend_test,zip';

    //容器已经安装的php8.4扩展
    private $dockerInstalledLocalExt84 = '';

    public function __construct()
    {
        echo '[INFO] mcrypt已经废弃使用openssl代替' . PHP_EOL;
        $this->dockerInstalledLocalExt70 = $this->dockerInstalledLocalExt84 = $this->getInstalledExt();
    }

    public function filterExt70()
    {
        //判断线上还有哪些需要安装的
        $onlineExt = explode(',', $this->onlineExt70);
        array_walk($onlineExt, function (&$value) {
            $value = strtolower($value);
        });

        //本地已经安装的
        $localExt = explode(',', $this->dockerInstalledLocalExt70);
        array_walk($localExt, function (&$value) {
            $value = strtolower($value);
        });

        //本地需要安装的
        $needInstallExt = array_diff($onlineExt, $localExt);

        //容器可以快速安装的
        $quickInstallExt = explode(',', $this->dockerQuickInstallExt70);
        array_walk($quickInstallExt, function (&$value) {
            $value = strtolower($value);
        });

        //获取可以快速安装的
        $quickInstallExt = array_intersect($quickInstallExt, $needInstallExt);

        //可以快速安装的
        echo "可以使用docker快速安装的扩展：" . implode(' ', $quickInstallExt) . PHP_EOL;

        //需要自己手动安装的
        $needInstallExt = array_diff($needInstallExt, $quickInstallExt);
        echo "需要自己手动安装的扩展：" . implode(' ', $needInstallExt) . PHP_EOL;

    }

    public function filterExt84()
    {
        //判断线上还有哪些需要安装的
        $onlineExt = explode(',', $this->onlineExt84);
        array_walk($onlineExt, function (&$value) {
            $value = strtolower($value);
        });

        //本地已经安装的
        $localExt = explode(',', $this->dockerInstalledLocalExt84);
        array_walk($localExt, function (&$value) {
            $value = strtolower($value);
        });

        //本地需要安装的
        $needInstallExt = array_diff($onlineExt, $localExt);

        //容器可以快速安装的
        $quickInstallExt = explode(',', $this->dockerQuickInstallExt84);
        array_walk($quickInstallExt, function (&$value) {
            $value = strtolower($value);
        });

        //获取可以快速安装的
        $quickInstallExt = array_intersect($quickInstallExt, $needInstallExt);

        //可以快速安装的
        echo "可以使用docker快速安装的扩展：" . implode(' ', $quickInstallExt) . PHP_EOL;

        //需要自己手动安装的
        $needInstallExt = array_diff($needInstallExt, $quickInstallExt);
        echo "需要自己手动安装的扩展：" . implode(' ', $needInstallExt) . PHP_EOL;
    }

    public function getInstalledExt()
    {
        $cmd = 'php -m';
        exec($cmd, $output, $return_var);
        if (empty($output)) {
            echo "执行失败" . PHP_EOL;
            exit;
        }

        $ext = [];
        foreach ($output as $item) {
            if (empty($item)) {
                continue;
            }

            if (in_array($item, $this->fileter)) {
                continue;
            }

            if ($item == 'Zend OPcache') {
                $ext[] = 'opcache';
                continue;
            }

            $ext[] = strtolower($item);
        }

        return implode(',', $ext);
    }

    /**
     * 获取php版本
     */
    public function getPhpVersion()
    {
        $cmd = 'php -v';
        exec($cmd, $output, $return_var);
        if (empty($output)) {
            echo "执行失败" . PHP_EOL;
            exit;
        }

        // 获取大版本和小版本
        $version = '';
        foreach ($output as $item) {
            if (preg_match('/^PHP ([0-9.]+)/', $item, $match)) {
                $version = $match[1];
                break;
            }
        }

        // 分割版本号
        $versionParts = explode('.', $version);
        $majorVersion = $versionParts[0] ?? ''; // 大版本
        $minorVersion = $versionParts[1] ?? ''; // 小版本

        echo "PHP 大版本: " . $majorVersion . PHP_EOL;
        echo "PHP 小版本: " . $minorVersion . PHP_EOL;

        return [
            'major' => $majorVersion,
            'minor' => $minorVersion,
            'full' => $version
        ];
    }

    // 根据PHP版本调用相应的方法
    public function run()
    {
        $versionInfo = $this->getPhpVersion();
        $majorVersion = $versionInfo['major'];
        $minorVersion = $versionInfo['minor'];

        $method = 'filterExt' . $majorVersion . $minorVersion;
        if (method_exists($this, $method)) {
            $this->$method();
        } else {
            // 如果没有特定版本的方法，则使用主版本方法
            $method = 'filterExt' . $majorVersion . '0';
            if (method_exists($this, $method)) {
                $this->$method();
            } else {
                echo "不支持的PHP版本: " . $versionInfo['full'] . PHP_EOL;
            }
        }
    }

    public function test()
    {
        $you = 'bcmath,ftp,gd,gettext,intl,mysqli,pcntl,pdo_mysql,shmop,soap,sockets,sysvsem,xmlrpc,zip,exif,igbinary,imagick,apcu,opcache,redis,bc,image,dom,iconv,mbstring,mysqlnd,openssl,pdo,tokenizer,xml,curl,bz2,yaf,imap,xdebug,swoole,pdo_pgsql,fileinfo,pgsql,calendar,gmp,core,ctype,date,filter,hash,json,libxml,mcrypt,memcache,memcached,pcre,pdo_sqlite,phar,posix,random,reflection,semplexml,spl,sqlite3,standard,sysvshm,xmlreader,xmlwriter,xsl,zlib,simplexml,session,phalcon';

        //和$onlineExt7比较,哪些是在$onlineExt7没有的
        $you = explode(',', $you);
        array_walk($you, function (&$value) {
            $value = strtolower($value);
        });

        $onlineExt = explode(',', $this->onlineExt84);
        array_walk($onlineExt, function (&$value) {
            $value = trim(strtolower($value));
        });

        $needInstallExt = [];
//        foreach ($onlineExt as $item){
//            if (!in_array($item, $you)){
//                $needInstallExt[] = $item;
//            }
//        }

        foreach ($you as $item) {
            $item = trim($item);
            if (!in_array($item, $onlineExt)) {
                $needInstallExt[] = $item;
            }
        }

//        $needInstallExt = array_diff($you, $onlineExt);
        echo "test需要安装的扩展：" . implode(' ', $needInstallExt) . PHP_EOL;
    }
}

$CheckExt = new CheckExt();
// 调用run方法根据PHP版本执行相应操作
$CheckExt->run();
