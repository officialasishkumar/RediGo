package main

import (
	"flag"
	"log"

	"github.com/officialasishkumar/redigo/config"
	"github.com/officialasishkumar/redigo/server"
)

func main() {
	setupFlags()
	log.Println("rolling the RediGo")
	server.RunAsyncTCPServer()
}

func setupFlags() {
	flag.StringVar(&config.Host, "host", "0.0.0.0", "host for the redigo server")
	flag.IntVar(&config.Port, "port", 7379, "port for the redigo server")
	flag.Parse()
}
