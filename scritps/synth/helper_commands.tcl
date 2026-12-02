
set INTERACTIVE 1

proc run_pass {command} {
    global INTERACTIVE

    puts "\n>>> $command"
    yosys $command
    yosys stat

    if {$INTERACTIVE} {
        puts "Press ENTER to continue"
        flush stdout
        gets stdin
    }
}


proc inspect_pass {command} {
    puts "\n================================"
    puts "Running: $command"
    puts "================================"

    yosys $command
    yosys stat

    puts "\nPress ENTER to continue..."
    flush stdout
    gets stdin
}




proc checkpoint {name} {
    set dir "build/checkpoints"

    file mkdir $dir

    yosys "tee -o $dir/${name}.stat stat"
    yosys "write_rtlil $dir/${name}.il"
}



proc reports {path, name} {
    
    #just draft but something like taht
    yosys tee -q -o $path/name.rpt stat
    
}