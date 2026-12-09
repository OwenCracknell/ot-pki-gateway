idf_component_register(SRCS "firmware_gateway.c"
                    INCLUDE_DIRS "."
                    REQUIRES esp_wifi esp_netif esp-tls nvs_flash esp_driver_uart
                    EMBED_TEXTFILES
                        "../cert/ca.crt"
                        "../cert/server.crt"
                        "../cert/server.key"
                    )
