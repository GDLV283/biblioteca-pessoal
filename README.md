# biblioteca-pessoal
Trabalho Final – Aplicação desenvolvida com Flutter Este projeto consiste em uma aplicação mobile desenvolvida utilizando Flutter e Dart com os conceitos trabalhados em aula e recursos da biblioteca Flutter e banco de dados Hive. O projeto envolve o registro do que está lendo, mantendo uma organização para não esquecer alguma leitura por lembretes.
------------------------
## 1. Nome do projeto: Estante Particular (biblioteca pessoal);

## 2. Problema, público-alvo e objetivo: A ideia do desenvolvimento do projeto surgiu da dificuldade de organizar e acompanhar minhas leituras pessoais, pois perdia marca páginas, perdendo o progresso em livros e mangás ou perdendo links de leituras virtuais armazenados em anotações. A Estante Particular permite reunir diversos tipos de leituras  em um único lugar, oferecendo a possibilidade de cadastro, consulta, edição e exclusão de leituras, além de acompanhar o progresso das leituras e visualizar estatísticas sobre os cadastros. Dessa forma, o projeto busca ajudar leitores que desejam catalogar suas leituras pessoais, tanto físicas quanto digitais. 

## 3. Nomes dos integrantes: Gabriela de Lima Vieira

## 4. Funcionalidades implementadas
- Cadastro, edição e exclusão de livros e fanfics;
- Listagem separada de livros e fanfics;
- Pesquisa e filtragem das leituras por título, autor e categoria;
- Consulta aos detalhes de cada livro ou fanfic cadastrada;
- Acompanhamento do progresso de leitura;
- Consulta de estatísticas sobre as leituras cadastradas;
- Organização das leituras por status ("Não iniciado", "Em andamento", "Abandonado", "Concluído")/
- Identificação automática de leituras abandonadas: leituras que permanecem 1 semana ou mais sem verificação são alteradas para "Abandonado";
- Solicitação de permissão para envio de notificações pelo navegador;
- Envio de notificações no navegador de aviso de: conclusão de leitura; retomada de leitura de uma obra abandonada; lembrar o usuário de retomar suas leituras;


## 5. Tecnologias e pacotes utilizados;
- Flutter: desenvolvimento de interface;
- Dart: linguagem de programação;
- Material UI (material_ui)(versão: 1.1.0): componentes de interface utilizados pelo projeto (foi feito mudança de material3 para material_ui);
- Hive CE (hive_ce)(versão: 2.24.0): persistência local dos dados, logo, é o banco de dados local;
- Hive CE Flutter (hive_ce_flutter)(versão: 2.6.0): faz integração do Hive CE com Flutter;
- URL Launcher (url_launcher)(versão: 6.3.3): abrir links externos (usado para fanfics);
- Flutter Local Notifications (flutter_local_notifications)(versão: 23.0.4): pacote utilizado para implementar notificações no navegador, permitindo informar o usuário sobre lembretes de leitura, abandono, retomada e conclusão de leitura de obras.

## 6. Estrutura do projeto;
``````
  lib/
    main.dart
    models/
         fanfic.dart
         livro.dart
    screens/
         tela_cadastro_fanfic.dart
         tela_cadastro_livro.dart
         tela_cadastro.dart
         tela_detalhes_fanfics.dart
         tela_detalhes_livros.dart
         tela_estatisticas.dart
         tela_inicio.dart
         tela_leituras.dart
    services/
         banco_dados.dart
         fanfic_service.dart
         livro_service.dart
         notificacao_service.dart
    widgets/
         item_fanfic.dart
         item_livro.dart
         lista_fanfics.dart
         lista_livros.dart
         tags.dart
``````````    
## 7. Versão do Flutter, plataforma e instruções de execução;
- Versão do Flutter: Flutter 3.50.0 
- Versão do Dart: Dart 3.14.0
- Plataforma: Windows (desktop), Chrome(web), Edge(web)
- Instruções de execução:
  
7.1. Instale Visual Studio Code e o configure;

7.2. Instale o Flutter;

7.3. Baixe o repositório OU clone o repositório (git clone https://github.com/GDLV283/biblioteca-pessoal)

7.4. Instale as dependências: flutter pub get

7.5 Execute o projeto no dispositivo ou emulador disponível: flutter run 

  7.5.1 O projeto como utiliza Hive CE, para utilizar uma porta específica no Flutter Web: flutter run -d chrome --web-port [NUMERO DA PORTA QUE DESEJA] (ex.:  flutter run -d chrome --web-port 5000 )
  7.5.1 O projeto como utiliza Hive CE, para utilizar uma porta específica no Flutter Web(abre uma instância de depuração do Chrome): flutter run -d chrome --web-port [NUMERO DA PORTA QUE DESEJA] (ex.:  flutter run -d chrome --web-port 5000 )
  
  7.5.2 Para executar diretamente no Chrome: flutter run -d chrome

Obs.: recomenda-se usar o mesmo navegador, perfil e endereço durante os testes, pois os dados persistidos no Hive CE para web dependem do armazenamento local do navegador é associado. 
  7.5.3 Para usar um perfil padrão do navegador no Flutter Web: flutter run -d web-server --web-port [NUMERO DA PORTA QUE DESEJA] (ex.:  flutter run -d web-server --web-port 5000 )

Obs.¹: se quiser abrir utilizando o comando constado em 7.5.3, abra o terminal no VSCode dentro do projeto e insira o comando, após isso o projeto tentará conectar, ao acaso do sucesso irá ser ofertado uma série de comandos Flutter, abra imediatamente o Chrome e digite http://localhost:[NUMERO DA PORTA QUE DESEJA]/ (ex.: localhost:5000). Se a conexão for constada como sucesso no terminal, estará funcional o projeto no Chrome. 

Obs.²: recomenda-se usar o mesmo navegador, perfil e endereço durante os testes, pois os dados persistidos no Hive CE para web dependem do armazenamento local do navegador é associado. 

## 8. Alternativa de acesso a dados escolhida:
- O projeto utiliza persistência local por meio do Hive CE. Dessa forma, as operações principais do projeto não dependem de uma API REST ou de conexão com a internet.

## 9. Informações sobre a persistência ou API utilizada;
- A aplicação utiliza o sistema de Boxes (caixas) do Hive CE para armazenar os dados de livros e fanfics. Dessa forma, todos os dados são armazenados localmente e permanecem disponíveis após o encerramento e reabertura do projeto, desde que o armazenamento local não seja apagado pelo usuário ou pelo sistema;
- As operações de cadastro, consulta, edição e exclusão são feitas por serviços específicos para livros e fanfics, mantendo a lógica de armazenamento separada dos componentes visuais.

## 10. Credenciais de demonstração, quando necessárias;
- O projeto não possui sistema autenticação de usuário e nem armazenamento de dados pessoais do mesmo. A implementação desse sistema poderá ser considerada para futuras versões.

## 11. Prints das principais telas;
  11.1 Tela Inicial
<img width="915" height="951" alt="image" src="https://github.com/user-attachments/assets/f62946e4-4f54-47f6-b22b-1532f89b15e7" />
<img width="934" height="954" alt="image" src="https://github.com/user-attachments/assets/1c30d329-cdba-4098-8e92-1c2293c716d1" />

  11.2 Tela de Leituras
  <img width="933" height="954" alt="image" src="https://github.com/user-attachments/assets/a1b40f78-4bc5-41e4-8890-a94dd7fd6d9a" />

  11.3.1 Tela de Cadastro de Livro
  <img width="933" height="957" alt="image" src="https://github.com/user-attachments/assets/86dcd9e1-9cf3-4e61-b1ce-7284e5866fef" />

  11.3.2 Tela de Cadastro de Fanfic
  <img width="936" height="964" alt="image" src="https://github.com/user-attachments/assets/20a80b0b-a4cd-4360-bd24-103a44c75ae7" />

  11.4.1 Tela de Detalhes de um Livro
  <img width="931" height="950" alt="image" src="https://github.com/user-attachments/assets/72683505-a40c-4ceb-9ad0-a0591770a5bf" />

  11.4.1.2 Tela de Detalhes de um Livro(modo edição)
  <img width="931" height="956" alt="image" src="https://github.com/user-attachments/assets/e92333fb-4dd0-4469-8cc9-07056e2d0218" />

  11.4.2 Tela de Detalhes de uma Fanfic
  <img width="870" height="959" alt="image" src="https://github.com/user-attachments/assets/d88b3e0e-fd32-47a3-a6ec-66bcb993bebb" />

  11.4.2.2 Tela de Detalhes de uma Fanfic(modo edição)
  <img width="875" height="958" alt="image" src="https://github.com/user-attachments/assets/ad1ff529-be6c-45ca-aaef-97153c57d165" />

  11.5 Tela de Estatísticas
  <img width="934" height="962" alt="image" src="https://github.com/user-attachments/assets/a6999421-78d8-4850-b8d7-b9d4506bc92d" />

  
## 12. Diagrama de fluxo de telas;
![Fluxo de telas]<img width="1920" height="1080" alt="Diagrama - Prog de Disp  Móveis" src="https://github.com/user-attachments/assets/306b1d25-82b5-40a0-a0b2-bc73b4c2cfad" />

   
## 13. Recurso adicional: finalidade, funcionamento e referências utilizadas;
   13.1 Notificações locais
    - O projeto utiliza o pacote flutter_local_notifications para a implementação o sistema de notificações na versão Web da aplicação; 
    - As notificações aparecem diretamente pelo navegador, dependendo da compatibilidade do navegador e da autorização concedida pelo usuário de permitir receber notificações. A solicitação de permissão é feita por um botão disponível na tela inicial, permitindo que o usuário escolha se deseja receber as notificações;
    - As notificações são utilizadas para informar e avisar o usuário sobre diferentes situações relacionadas à alterações no progresso das obras, sendo elas:
       - Retomada: notificação exibida quando o usuário volta a atualizar o progresso de uma leitura que estava com o status "Abandonado";
       - Concluída: notificação exibida quando o progresso registrado atinge o total de páginas ou capítulos da obra;
       - Lembrete de leitura: notificação exibida quando uma leitura permanece por aproximadamente seis dias sem atualização;
       - Abandonada: notificação exibida quando uma leitura atinge sete dias ou mais sem atualização e tem seu status alterado automaticamente para "Abandonado".
       
   13.2 Sistema de lembretes e identificação automática de leituras abandonadas
    - O projeto tem implementado um sistema para acompanhamento de inatividade das leituras cadastradas para ajudar o usuário a lembrar de obras esquecidas ou que deixou de acompanhar;
    - O sistema sistema utiliza a data da última verificação de cada livro ou fanfic e a compara com a data atual usando DateTime.now(). 
    - Quando uma leitura com status "Em andamento" permanece por aproximadamente seis dias sem atualização, o sistema envia uma notificação lembrando o usuário de retomar a leitura;
    - Ao atingir sete dias ou mais sem atualização, o status da leitura é alterado automaticamente para "Abandonado". A obra também passa a ser exibida na seção "Esqueceu? Leia mais tarde", a qual serve para organizar as obras por tempo de inatividade, dando prioridade àquelas que estão há mais tempo sem atualização;
    
  
## 14. Limitações conhecidas;
- O projeto utiliza armazenamento local, por conta disso, não existe sincronização automática entre diferentes dispositivos;
- Inicialmente, a ideia de importação automática de informações de livros e fanfics através de sites externos, porém, houve a dificuldade em relação a obtenção e ao processamento dessas informações, além de limitações do acesso a determinados sites;
- Mais formas para filtragem na localização das obras que deseja na aba de leituras está nos planos futuros da aplicação, por enquanto foi implementado apenas busca por: Títulos, Autores e Categorias. (ex.: Fantasia, Mistério, Ficção);
- A verificação dos períodos de inatividade para reconhecimento que uma obra foi esquecida ocorre durante a execução da aplicação, quando os dados são carregados. Portanto, o sistema não realiza verificações diárias em segundo plano com a aplicação fechada;
- O sistema de notificações além de depender da permissão concedida pelo usuário ao navegador, precisa ter compatibilidade com as notificações Web;
- As notificações não são agendadas para horários específicos. Elas são geradas quando a aplicação faz as verificações ou identifica uma alteração no progresso de alguma leitura.

## 15. Link do vídeo: 


CASO ALGUM PROBLEMA USE E REPORTE O RESULTADO DE VOLTA: flutter analyze
----------------------------------
Observação: ocorreu de duas pastas sendo acusadas de "file hidden" e não foi possível o upload da pasta em si, colocar os seguintes arquivos dentro das seguintes pastas:
- .idea: libraries; runConfigurations; modules.xml; workspace.xml;
- .vscode: settings.json
CASO FOREM PASTAS GERADAS AO RODAR O PROJETO, IGNORE O DOWNLOAD DELAS
---------
IGNORE O DOWNLOAD DOS ARQUIVOS .rar E .zip , SE ENCONTRAM NELES OS ARQUIVOS ANTIGOS DO PROJETO
