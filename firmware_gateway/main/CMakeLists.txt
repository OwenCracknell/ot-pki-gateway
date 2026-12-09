idf_component_register(SRCS "firmware_gateway.c"
                    INCLUDE_DIRS "."
                    REQUIRES esp_wifi esp_netif esp-tls nvs_flash esp_driver_uart
                    EMBED_TXTFILES
                        "../certs/ca.crt"
                        "../certs/server.crt"
                        "../certs/server.key"
                    )
