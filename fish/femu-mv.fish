function femu-mv
    if test (count $argv) -lt 1
        echo "usage: femu-mv <file>" >&2
        return 1
    end
    scp -P 8080 -i ~/images/femu-guest-key -o StrictHostKeyChecking=no $argv[1] femu@localhost:~
end