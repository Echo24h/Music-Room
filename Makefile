.PHONY: all clean fclean re

all:
	docker compose up --build -d

clean:
	docker compose down

fclean:
	docker compose down -v --rmi local --remove-orphans

re: fclean all
