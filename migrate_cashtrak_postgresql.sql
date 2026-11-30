\set ON_ERROR_STOP on
\encoding UTF8
-- CashTrak 6.x sample migration for psql, starting in the postgres database.
-- Source: five seed .txt files from the PB 6.5 Application Gallery.
-- Schema: corresponding vendor schema in ctsyc.sql, adapted to PostgreSQL.
-- CREATE DATABASE deliberately stops the script if cashtrak already exists.
-- No data from a running XP instance is included in this migration.

CREATE DATABASE cashtrak WITH TEMPLATE template0 ENCODING 'UTF8';
\connect cashtrak

BEGIN;
SET LOCAL search_path = public, pg_catalog;

CREATE TABLE check_codes (
    code_category char(4) NOT NULL,
    code_value char(6) PRIMARY KEY,
    code_display varchar(50) NOT NULL,
    acct_balance numeric(19, 4) NOT NULL,
    acct_number varchar(30)
);

CREATE TABLE check_detail (
    account_code char(6) NOT NULL REFERENCES check_codes (code_value),
    balance_type char(1) NOT NULL,
    exp_category1 char(6) NOT NULL,
    exp_category2 char(6) NOT NULL,
    posting_date timestamp without time zone NOT NULL,
    check_number char(5) NOT NULL,
    trans_number char(5) NOT NULL,
    description char(50) NOT NULL,
    trans_amount numeric(19, 4) NOT NULL,
    exp_amount numeric(19, 4) NOT NULL,
    memo_fld varchar(40),
    post_type char(1) NOT NULL,
    tax_exempt char(1) NOT NULL,
    PRIMARY KEY (account_code, posting_date, check_number, trans_number, description, trans_amount)
);

CREATE TABLE check_history (
    LIKE check_detail INCLUDING INDEXES
);

CREATE TABLE check_budget (
    exp_category1 char(10) NOT NULL,
    exp_category2 char(10),
    month integer NOT NULL,
    year integer NOT NULL,
    month_budget numeric(19, 4) NOT NULL,
    year_budget numeric(19, 4) NOT NULL,
    PRIMARY KEY (exp_category1, month, year)
);

CREATE TABLE check_recurring (
    account_code char(6) NOT NULL,
    exp_category1 char(6) NOT NULL,
    exp_category2 char(6) NOT NULL,
    last_posting_date timestamp without time zone,
    frequency char(1) NOT NULL,
    pay_date1 char(5) NOT NULL,
    pay_date2 char(5),
    description char(50) NOT NULL,
    trans_amount numeric(19, 4) NOT NULL,
    memo_fld varchar(40),
    post_type char(1) NOT NULL,
    tax_exempt char(1) NOT NULL,
    notification_days integer,
    PRIMARY KEY (account_code, description, trans_amount)
);

COPY check_codes (code_category, code_value, code_display, acct_balance, acct_number) FROM STDIN WITH (FORMAT csv, NULL '\N');
ACCT,CC01,1st National MasterCard,500.00,1234-5678-1234-5678
ACCT,CC02,Fashion World,22.07,1235-5689
ACCT,CC03,House of Stephan,0,006789-5
ACCT,CC04,Major Department Store,523.25,0288-698-566
ACCT,CC07,Brand-Name Retailers,0,125/2-6694
ACCT,CC11,Discover,0,9876-5432-9876-5432
ACCT,CHK01,1st National Checking,4476.00,07125-5636
ACCT,LOAN01,1st National Auto Loan,11622.35,0039-4990-299
ACCT,LOAN02,Pay-Me-First Mortgage Corp.,105000.00,178879-2
ACCT,SAV01,1st National Savings,76499.00,07125-5636
ACCT,SAV02,1st National CD's,0,0569-2252
ACCT,SAV03,1st National IRA,45000.00,12-55*98
EXP1,A,Income,0,\N
EXP1,E1,Monthly Budget,0,\N
EXP1,E3,Fees & Taxes,0,\N
EXP1,E4,"Food, Gas & Cash",0,\N
EXP1,E5,Medical / Dental,0,\N
EXP1,E6,Non-Essential Extras,0,\N
EXP1,E7,UnPlanned,0,\N
EXP1,E8,Gifts / Charities,0,\N
EXP1,E9,Personal Fitness,0,\N
EXP1,INT,Interest Paid,0,\N
EXP1,X,Exclude,0,\N
EXP2,AF,Auto Fees,0,\N
EXP2,AI,Auto Insurance,0,\N
EXP2,AR,Auto Repairs,0,\N
EXP2,AU,Auto Loan,0,\N
EXP2,BC,Bank Fees,0,\N
EXP2,BE,Beauty Supplies,0,\N
EXP2,BS,Business Supplies,0,\N
EXP2,CA,Cash,0,\N
EXP2,CH,Charities,0,\N
EXP2,CINT,Credit Card Interest,0,\N
EXP2,CL,Clothing,0,\N
EXP2,CO,Home Maintenance,0,\N
EXP2,CONDO,Condo Fee,0,\N
EXP2,DE,Dental Care,0,\N
EXP2,EC,Electric,0,\N
EXP2,ET,Entertainment,0,\N
EXP2,EY,Eye Care / Glasses,0,\N
EXP2,FO,Food,0,\N
EXP2,FTAX,Federal Income Taxes,0,\N
EXP2,GA,Gasoline,0,\N
EXP2,GF,Gifts,0,\N
EXP2,GH,Gas Heat,0,\N
EXP2,HF,Health + Fitness,0,\N
EXP2,HG,Home Goods,0,\N
EXP2,HI,Home Insurance,0,\N
EXP2,IE,Investment Expense / Fee,0,\N
EXP2,II,Income - Interest,0,\N
EXP2,IO,Income - Other,0,\N
EXP2,IS,Income - Salary,0,\N
EXP2,ME,Medical Care,0,\N
EXP2,MG,Mortgage + Taxes,0,\N
EXP2,PH,Phone,0,\N
EXP2,PT,Pet Care,0,\N
EXP2,STAX,State Income Taxes,0,\N
EXP2,VC,Vacation,0,\N
EXP2,WS,Water/Sewer,0,\N
EXP2,XX,Exclude from Analysis,0,\N
NAME,BALL,Richard Hurtz D.D.S.,0,002-15566566566250
NAME,BANC,Pay-Me-First Mortgage Corp.,0,\N
NAME,BRAD,Discount Warehouse,0,\N
NAME,BRESS,Ronald Sayah M.D.,0,\N
NAME,CALD,U-Save-With-Us,0,\N
NAME,CELLN,Cellular Phone Carriers,0,987-65-4321
NAME,CGAS,Stay-Warm Gas Company,0,\N
NAME,CITI,1st National MasterCard,0,85856445
NAME,COMPU,CompuServe,0,\N
NAME,CTS,Things-R-Us,0,\N
NAME,CWT,Major Department Store,0,\N
NAME,DEP,*** Deposit ***,0,\N
NAME,DISC,Discover,0,\N
NAME,EDW,P&Q's Market,0,\N
NAME,ELEC,Bright Electric Light Plant,0,779115-6
NAME,FARMS,Home Sweet Home Condo Trust,0,\N
NAME,FBARN,Fashion World,0,\N
NAME,FBUG,Just Dresses,0,\N
NAME,FLEET,1st National Service Fee,0,\N
NAME,GT,The Greenery Nursery,0,1255-1155
NAME,HITM,Lucky You Fashion,0,\N
NAME,HOMED,Home Builder's Warehouse,0,\N
NAME,INTC,--- Interest Charge ---,0,\N
NAME,INTI,*** Interest ***,0,\N
NAME,JIFFY,Lubes-R-Us,0,1234-5678-1234-5678
NAME,LAHEY,Fix-em-up Medical Center,0,\N
NAME,LECH,Rondell's Department,0,\N
NAME,LL,It's You Hair Salon,0,\N
NAME,MARSH,Kingston's,0,\N
NAME,MAXX,R.T. Brown's,0,658-488-122-8
NAME,MET,Fender-Bender Auto Insurance,0,\N
NAME,MOBIL,Pump-It Gas,0,\N
NAME,NYNX,Reach Out Telephone,0,\N
NAME,PAY,--- Payment ---,0,\N
NAME,PAYR,Payroll Deduction,0,\N
NAME,PETS,Pets for You ,0,\N
NAME,PIER1,Elegant Imports,0,\N
NAME,S&S,Come & Shop,0,185969-125-128-115-5
NAME,STAP,Office Supplies Warehouse,0,1255-1155
NAME,TRANS,--- Transfer ---,0,\N
NAME,VOID,*** VOID ***,0,\N
NAME,WATER,Water/Sewer Dept.,0,9876-5432-9876-5432
NAME,WITH,--- Withdrawal ---,0,\N
\.

COPY check_detail (account_code, balance_type, exp_category1, exp_category2, posting_date, check_number, trans_number, description, trans_amount, exp_amount, memo_fld, post_type, tax_exempt) FROM STDIN WITH (FORMAT csv, NULL '\N');
CC04,Y,X,XX,1994-07-01,3046,    ,--- Payment ---,-523.25,523.25,\N,P,N
CC04,Y,E6,CL,1994-07-19,    ,C003,Miscellaneous,28.74,28.74,\N,C,N
CC03,Y,E6,CL,1994-08-02,    ,    ,Socks,13.50,13.50,\N,C,N
CC04,Y,X,XX,1994-09-01,    ,    ,--- Payment ---,-28.74,28.74,\N,P,N
CC03,Y,X,XX,1994-09-01,3078,    ,--- Payment ---,-13.50,13.50,\N,P,N
CC04,Y,E6,CL,1994-09-13,    ,C005,Sportswear,73.97,73.97,\N,C,N
CC04,Y,E6,CL,1994-09-21,    ,C006,Shoes,24.49,24.49,\N,C,N
CC04,Y,X,XX,1994-10-25,3100,    ,--- Payment ---,-98.46,98.46,\N,P,N
CC04,Y,E6,CL,1994-11-24,    ,C008,"Dresses, Etc",116.99,116.99,\N,C,N
CC04,Y,X,XX,1995-01-01,3123,    ,--- Payment ---,-116.99,116.99,\N,P,N
CC03,Y,E8,GF,1995-01-22,    ,    ,Bath Towels,35.66,35.66,\N,C,N
CC07,Y,E6,CL,1995-02-28,    ,S001,Clothing,12.99,12.99,\N,C,N
CC03,Y,X,XX,1995-03-01,3154,    ,--- Payment ---,-35.66,35.66,\N,P,N
CC07,Y,X,XX,1995-04-01,3159,S002,--- Payment ---,-12.99,12.99,\N,P,N
CC01,Y,E8,GF,1995-04-17,    ,72,Rondell's Department,83.98,83.98,\N,C,N
CC01,Y,E6,CL,1995-04-17,    ,73,R.T. Brown's,24.99,24.99,\N,C,N
CC01,Y,E8,GF,1995-04-18,    ,76,U-Save-With-Us,69.53,69.53,\N,C,N
CC01,Y,E7,BS,1995-04-23,    ,74,Software King,141.11,141.11,\N,C,Y
CC01,Y,E7,BS,1995-04-24,    ,75,Software King,-10.45,-10.45,\N,C,Y
CC01,Y,E8,GF,1995-04-26,    ,76,Rondell's Department,-23.08,-23.08,\N,C,N
CC01,Y,E6,CL,1995-04-26,    ,78,Kingston's,76.82,76.82,\N,C,N
CC01,Y,E7,BS,1995-04-26,    ,77,Office Supplies Warehouse,418.95,418.95,\N,C,N
CC01,Y,X,XX,1995-05-01,3174,    ,--- Payment ---,-337.40,337.40,\N,P,N
CC01,Y,X,XX,1995-06-01,3189,    ,--- Payment ---,-444.45,444.45,\N,P,N
CC01,Y,E7,HG,1995-06-06,    ,80,Appliance City,419.97,419.97,\N,C,N
CC04,Y,E6,CL,1995-06-30,    ,C001,Sweater,29.80,29.80,\N,C,N
CC01,Y,X,XX,1995-07-01,3203,    ,--- Payment ---,-419.97,419.97,\N,P,N
CC01,Y,E8,GF,1995-07-11,    ,83,Bath Merchants,29.88,29.88,\N,C,N
CC01,Y,E7,HG,1995-07-07,    ,82,The Greenery Nursery,21.98,21.98,\N,C,N
CC01,Y,E8,GF,1995-07-18,    ,86,U-Save-With-Us,28.80,28.80,\N,C,N
CC01,Y,E8,GF,1995-07-18,    ,85,U-Save-With-Us,37.60,37.60,\N,C,N
CC01,Y,E8,GF,1995-07-18,    ,88,U-Save-With-Us,35.24,35.24,\N,C,N
CC01,Y,E8,GF,1995-07-19,    ,87,The Book Store,31.40,31.40,\N,C,N
SAV01,Y,A,II,1995-08-12,    ,    ,*** Interest ***,46.35,-46.35,\N,C,N
CC01,Y,E8,GF,1995-07-21,    ,89,Office Supplies Warehouse,20.98,20.98,\N,C,N
CC01,Y,E8,GF,1995-07-24,    ,95,U-Save-With-Us,-20.99,-20.99,\N,C,N
CC01,Y,E8,GF,1995-07-28,    ,93,Skaff's Florist,63.00,63.00,\N,C,N
CC01,Y,X,XX,1995-08-07,3215,    ,--- Payment ---,-282.89,282.89,\N,P,N
CC01,Y,E3,AF,1995-08-07,    ,91,Auto Club Annual Fee,35.00,35.00,\N,C,N
CC01,Y,E6,CL,1995-08-15,    ,96,Discount Warehouse,62.99,62.99,\N,C,N
CC01,Y,E6,CL,1995-08-16,    ,95,Kingston's,22.50,22.50,\N,C,N
SAV01,Y,E4,CA,1995-08-26,    ,7818,--- Withdrawal ---,-100.00,100.00,\N,C,N
SAV01,Y,E4,CA,1995-08-30,    ,8824,--- Withdrawal ---,-100.00,100.00,\N,C,N
CC01,Y,X,XX,1995-09-01,3230,    ,--- Payment ---,-85.49,85.49,\N,P,N
SAV01,Y,E3,BC,1995-09-06,    ,1373,Bank Service Fee,-1.25,1.25,\N,C,N
SAV01,Y,E4,CA,1995-09-06,    ,1373,--- Withdrawal ---,-100.00,100.00,\N,C,N
SAV01,Y,A,II,1995-09-10,    ,    ,*** Interest ***,53.63,-53.63,\N,C,N
SAV01,Y,E4,CA,1995-09-12,    ,1879,--- Withdrawal ---,-100.00,100.00,\N,C,N
SAV01,Y,E3,BC,1995-09-12,    ,1879,Bank Service Fee,-1.25,1.25,\N,C,N
SAV01,Y,E4,CA,1995-09-13,    ,4964,--- Withdrawal ---,-60.00,60.00,\N,C,N
SAV01,Y,E4,CA,1995-09-19,    ,3488,--- Withdrawal ---,-100.00,100.00,\N,C,N
CC03,Y,E6,CL,1995-10-03,    ,    ,Handbags,20.46,20.46,\N,C,N
SAV01,Y,E4,CA,1995-10-09,    ,7386,--- Withdrawal ---,-60.00,60.00,\N,C,N
SAV01,Y,A,II,1995-10-11,    ,    ,*** Interest ***,52.10,-52.10,\N,C,N
SAV01,Y,E4,CA,1995-10-12,    ,4729,--- Withdrawal ---,-100.00,100.00,\N,C,N
SAV01,Y,E3,BC,1995-10-12,    ,4729,Bank Service Fee,-1.25,1.25,\N,C,N
SAV01,Y,E4,CA,1995-10-17,    ,9343,--- Withdrawal ---,-100.00,100.00,\N,C,N
SAV01,Y,E4,CA,1995-10-23,    ,5878,--- Withdrawal ---,-50.00,50.00,\N,C,N
SAV01,Y,E3,BC,1995-10-23,    ,5878,Bank Service Fee,-1.25,1.25,\N,C,N
CC03,Y,X,XX,1995-10-30,3253,    ,--- Payment ---,-20.46,20.46,\N,P,N
SAV01,Y,E4,CA,1995-11-01,    ,3037,--- Withdrawal ---,-100.00,100.00,\N,C,N
SAV01,Y,A,II,1995-11-13,    ,    ,*** Interest ***,52.79,-52.79,\N,C,N
SAV01,Y,E4,CA,1995-11-16,    ,6881,--- Withdrawal ---,-80.00,80.00,\N,C,N
CC01,Y,E7,CO,1995-11-23,    ,100,Home Builder's Warehouse,70.60,70.60,\N,C,N
CC01,Y,E7,HG,1995-11-24,    ,101,The Greenery Nursery,26.15,26.15,\N,C,N
CC01,Y,E7,HG,1995-11-24,    ,99,The Greenery Nursery,49.08,49.08,\N,C,N
CC01,Y,E6,CL,1995-11-26,    ,102,Lucky You Fashion,43.99,43.99,\N,C,N
CC01,Y,E6,CL,1995-12-01,    ,103,R.T. Brown's,58.11,58.11,\N,C,N
CC01,Y,X,XX,1995-12-04,    ,108,Major Airline,255.60,255.60,\N,C,N
CC01,Y,E8,GF,1995-12-07,    ,104,The Greenery Nursery,37.76,37.76,\N,C,N
CC01,Y,E7,CO,1995-12-07,    ,107,Home Builder's Warehouse,34.32,34.32,\N,C,N
CC01,Y,E7,CO,1995-12-07,    ,106,Home Builder's Warehouse,16.73,16.73,\N,C,N
SAV01,Y,A,II,1995-12-12,    ,    ,*** Interest ***,50.78,-50.78,\N,C,N
LOAN01,Y,X,XX,1995-12-13,3273,    ,--- Payment ---,-283.65,283.65,\N,P,N
LOAN01,Y,X,XX,1995-12-13,    ,    ,--- Interest Charge ---,31.56,-31.56,\N,C,N
CC01,Y,X,XX,1995-12-27,    ,109,Comfy Inns,176.90,176.90,\N,C,N
CC01,Y,E6,CL,1995-12-28,    ,108,Lucky You Fashion,-11.04,-11.04,\N,C,N
CC01,Y,X,XX,1996-01-01,3289,    ,--- Payment ---,-758.20,758.20,\N,P,N
CC01,Y,X,XX,1996-01-05,    ,110,Office Supplies Warehouse,33.23,-33.23,\N,C,N
LOAN01,Y,X,XX,1996-01-13,    ,    ,--- Interest Charge ---,45.68,-45.68,\N,C,N
LOAN01,Y,X,XX,1996-01-13,3285,    ,--- Payment ---,-283.65,283.65,\N,P,N
SAV01,Y,A,II,1996-01-14,    ,    ,*** Interest ***,49.65,-49.65,\N,C,N
SAV01,Y,E4,CA,1996-01-18,    ,3693,--- Withdrawal ---,-40.00,40.00,\N,C,N
CC01,Y,INT,CINT,1996-01-19,    ,113,--- Interest Charge ---,6.76,6.76,\N,C,N
SAV01,Y,E4,CA,1996-01-24,    ,5053,--- Withdrawal ---,-100.00,100.00,\N,C,N
CC01,Y,E7,PT,1996-01-27,    ,111,Pets for You ,44.59,44.59,\N,C,N
CC01,Y,E7,PT,1996-01-27,    ,112,Pets for You ,37.52,37.52,\N,C,N
CC01,Y,X,XX,1996-02-01,3300,    ,--- Payment ---,-122.10,122.10,\N,P,N
LOAN01,Y,X,XX,1996-02-13,3302,    ,--- Payment ---,-283.65,283.65,\N,P,N
LOAN01,Y,X,XX,1996-02-13,    ,    ,--- Interest Charge ---,50.01,-50.01,\N,C,N
SAV01,Y,A,II,1996-02-14,    ,    ,*** Interest ***,47.56,-47.56,\N,D,N
SAV01,Y,X,XX,1996-02-28,    ,4129,--- Transfer ---,-2000.00,2000.00,\N,C,N
SAV01,Y,X,XX,1996-03-01,    ,61852,*** Deposit ***,2000.00,-2000.00,\N,D,N
CC01,Y,E8,GF,1996-03-06,    ,113,U-Save-With-Us,57.16,57.16,\N,C,N
CC01,Y,E7,BS,1996-03-09,    ,119,American Circle Magazine,16.00,16.00,\N,C,Y
SAV01,Y,A,II,1996-03-12,    ,    ,*** Interest ***,46.89,-46.89,\N,D,N
LOAN01,Y,X,XX,1996-03-13,    ,    ,--- Interest Charge ---,39.75,-39.75,\N,C,N
LOAN01,Y,X,XX,1996-03-13,3317,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC01,Y,X,XX,1996-03-18,    ,116,El Tora Restaurante,53.57,-53.57,\N,C,N
CC01,Y,X,XX,1996-03-19,    ,114,No-Tell Motel,194.21,-194.21,\N,C,N
CC01,Y,X,XX,1996-03-19,    ,117,Rent-A-Car,121.49,-121.49,\N,C,N
CC01,Y,X,XX,1996-03-20,    ,118,Major Airlines,451.65,-451.65,\N,C,N
CC01,Y,E8,GF,1996-03-28,    ,119,Jouet DeVille Toys,23.05,23.05,\N,C,N
CC01,Y,X,XX,1996-04-01,3329,    ,--- Payment ---,-917.13,917.13,\N,P,N
CC01,Y,E7,BS,1996-04-04,    ,121,Rondell's Department,2278.50,2278.50,\N,C,Y
LOAN01,Y,X,XX,1996-04-13,    ,    ,--- Interest Charge ---,40.99,-40.99,\N,C,N
LOAN01,Y,X,XX,1996-04-13,3333,    ,--- Payment ---,-283.65,283.65,\N,P,N
SAV01,Y,A,II,1996-04-14,    ,    ,*** Interest ***,50.12,-50.12,\N,D,N
LOAN01,Y,X,XX,1996-05-01,    ,    ,--- Interest Charge ---,43.33,-43.33,\N,C,N
LOAN01,Y,X,XX,1996-05-01,3338,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC01,Y,E7,BS,1996-05-10,    ,122,Office Supplies Warehouse,102.38,102.38,\N,C,N
SAV01,Y,A,II,1996-05-13,    ,    ,*** Interest ***,45.25,-45.25,\N,C,N
CC01,Y,INT,CINT,1996-05-21,    ,    ,--- Interest Charge ---,29.05,29.05,\N,C,Y
CC01,Y,E6,PH,1996-05-22,    ,123,National Mobile Comm.,94.96,94.96,\N,C,N
CC01,Y,X,XX,1996-06-01,3356,    ,Split Payment from 1st National Checking,-1253.90,1253.90,\N,P,N
CC11,Y,E7,HG,1996-06-03,    ,1,Tom's WholeSale Club,72.37,72.37,\N,C,N
CC04,Y,E6,CL,1996-06-05,    ,C011,Boots,29.99,29.99,\N,C,N
CC04,Y,E6,CL,1996-06-05,    ,C010,"Coats, etc. ",198.46,198.46,\N,C,N
CC01,Y,E6,CL,1996-06-12,    ,124,Accessory Palace,12.60,12.60,\N,C,N
SAV01,Y,X,XX,1996-06-13,    ,5671,--- Transfer ---,-300.00,300.00,\N,W,N
LOAN01,Y,X,XX,1996-06-13,    ,    ,--- Interest Charge ---,36.55,-36.55,\N,C,N
LOAN01,Y,X,XX,1996-06-13,3355,    ,--- Payment ---,-283.65,283.65,\N,P,N
SAV01,Y,A,II,1996-06-14,    ,    ,*** Interest ***,45.99,-45.99,\N,D,N
CC11,Y,E6,CL,1996-06-20,    ,2,U-Save-With-Us,58.85,58.85,"Jeans, Gift, Shoes, Watch",C,N
CC11,Y,E6,CL,1996-06-25,    ,3,R.T. Brown's,120.36,120.36,"Pant Suit, Watches",C,N
CC04,Y,E6,CL,1996-06-25,    ,C012,Coats,129.99,129.99,\N,C,N
CC11,Y,X,XX,1996-07-01,3364,    ,--- Payment ---,-72.37,72.37,\N,P,N
CC01,Y,X,XX,1996-07-01,3365,    ,Split Payment from 1st National Checking,-1263.58,1263.58,\N,P,N
CC04,Y,X,XX,1996-07-01,3363,    ,--- Payment ---,-228.45,228.45,\N,P,N
CC11,Y,X,XX,1996-07-02,    ,4,Office Supplies Warehouse,104.15,-104.15,\N,C,N
CC01,Y,E7,HG,1996-07-03,    ,125,The Greenery Nursery,33.17,33.17,\N,C,N
CC11,Y,E6,CL,1996-07-03,    ,5,Elegant Imports,56.55,56.55,Xmas Dress,C,N
CC11,Y,E6,CL,1996-07-04,    ,9,R.T. Brown's,-20.99,-20.99,\N,C,N
CC11,Y,E6,CL,1996-07-04,    ,7,Kingston's,33.66,33.66,\N,C,N
CC11,Y,E9,BE,1996-07-04,    ,6,Bath & Body Store,24.15,24.15,\N,C,N
CC11,Y,E6,CL,1996-07-04,    ,8,Kingston's,22.81,22.81,Handbag,C,N
CC04,Y,INT,CINT,1996-07-10,    ,    ,--- Interest Charge ---,12.25,12.25,\N,W,N
CC11,Y,E6,CL,1996-07-11,    ,11,R.T. Brown's,27.33,27.33,\N,C,N
SAV01,Y,A,II,1996-07-13,    ,    ,*** Interest ***,47.85,-47.85,\N,D,N
LOAN01,Y,X,XX,1996-07-13,    ,    ,--- Interest Charge ---,41.02,-41.02,\N,C,N
LOAN01,Y,X,XX,1996-07-13,3366,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC01,Y,E8,GF,1996-07-17,    ,127,Auto Detailers,29.00,29.00,\N,C,N
SAV01,Y,A,IO,1996-07-22,    ,6776,--- Deposit ---,2097.07,-2097.07,\N,D,N
SAV01,Y,X,XX,1996-07-22,    ,6777,--- Transfer ---,-1000.00,1000.00,\N,W,N
CC04,Y,X,XX,1996-08-01,3375,    ,--- Payment ---,-129.99,129.99,\N,P,N
CC01,Y,E3,AF,1996-08-02,    ,129,Auto Club Annual Fee,39.00,39.00,\N,C,N
SAV01,Y,A,IO,1996-08-03,    ,8914,--- Deposit ---,9684.50,-9684.50,\N,D,N
CC04,Y,INT,CINT,1996-08-10,    ,    ,--- Interest Charge ---,10.35,10.35,\N,W,N
CC01,Y,X,XX,1996-08-10,3381,    ,Split Payment from 1st National Checking,-106.09,106.09,\N,P,N
CC11,Y,X,XX,1996-08-12,3382,    ,--- Payment ---,-426.87,426.87,\N,P,N
SAV01,Y,A,II,1996-08-13,    ,    ,*** Interest ***,50.88,-50.88,\N,D,N
LOAN01,Y,X,XX,1996-08-13,    ,    ,--- Interest Charge ---,34.60,-34.60,\N,C,N
LOAN01,Y,X,XX,1996-08-13,3377,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC04,Y,E6,CL,1996-08-14,    ,C013,Sweaters,89.23,89.23,"2 Tops, 2 Earrings",C,N
CC11,Y,E8,GF,1996-08-25,    ,13,Discount Warehouse,83.99,83.99,\N,C,N
LOAN02,Y,X,XX,1996-09-01,3391,    ,--- Payment ---,-779.00,779.00,\N,P,N
CC01,Y,E4,GA,1996-09-05,    ,129,Pump-It Gas,17.00,17.00,\N,C,N
CC04,Y,INT,CINT,1996-09-10,    ,    ,--- Interest Charge ---,12.89,12.89,\N,W,N
SAV01,Y,A,II,1996-09-13,    ,    ,*** Interest ***,49.63,-49.63,\N,D,N
LOAN01,Y,X,XX,1996-09-13,    ,    ,--- Interest Charge ---,28.57,-28.57,\N,P,N
LOAN01,Y,X,XX,1996-09-13,3398,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC11,Y,E7,BS,1996-09-17,    ,15,Software King,51.96,51.96,PB Desktop,C,N
SAV02,Y,X,XX,1996-09-18,    ,CD2,--- Deposit ---,5000.00,-5000.00,\N,D,N
SAV02,Y,X,XX,1996-09-18,    ,CD1,--- Deposit ---,5000.00,-5000.00,\N,D,N
SAV01,Y,X,XX,1996-09-18,    ,    ,--- Purchase CD ---,-10000.00,10000.00,\N,W,N
CC11,Y,E7,BS,1996-09-19,    ,16,Software King,26.20,26.20,PB for Dummies,C,N
SAV01,Y,A,II,1996-09-21,    ,    ,*** Interest ***,49.10,-49.10,\N,D,N
SAV01,Y,A,II,1996-09-24,    ,    ,*** Interest ***,51.35,-51.35,\N,D,N
CC04,Y,X,XX,1996-10-01,3400,    ,--- Payment ---,-89.23,89.23,\N,P,N
CC01,Y,X,XX,1996-10-01,3403,    ,Split Payment from 1st National Checking,-17.00,17.00,\N,P,N
LOAN02,Y,X,XX,1996-10-01,    ,    ,--- Interest Charge ---,554.24,-554.24,\N,C,N
LOAN02,Y,X,XX,1996-10-01,3405,    ,--- Payment ---,-779.00,779.00,\N,P,N
CC04,Y,INT,CINT,1996-10-10,    ,    ,--- Interest Charge ---,11.67,11.67,\N,W,N
CC04,Y,E6,CL,1996-10-11,    ,C014,Handbag,65.10,65.10,\N,C,N
LOAN01,Y,X,XX,1996-10-13,    ,    ,--- Interest Charge ---,41.72,-41.72,\N,P,N
LOAN01,Y,X,XX,1996-10-13,3409,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC11,Y,X,XX,1996-10-15,3410,    ,--- Payment ---,-162.14,162.14,\N,P,N
SAV03,Y,X,XX,1996-10-23,    ,    ,Transfer from IRA,4796.81,-4796.81,IRA Transfer,D,N
SAV02,Y,A,II,1996-10-27,    ,    ,*** Interest ***,52.06,-52.06,\N,D,N
SAV01,Y,A,II,1996-10-27,    ,    ,*** Interest ***,50.68,-50.68,\N,D,N
CC04,N,X,XX,1996-11-01,3423,    ,--- Payment ---,-65.10,65.10,\N,P,N
LOAN02,Y,X,XX,1996-11-01,    ,    ,--- Interest Charge ---,553.12,-553.12,\N,C,N
LOAN02,Y,X,XX,1996-11-01,3425,    ,--- Payment ---,-683.00,683.00,\N,P,N
CC11,Y,X,XX,1996-11-02,    ,17,Major Airline,1315.50,-1315.50,\N,C,N
CC11,Y,X,XX,1996-11-06,    ,19,Comfy Rooms Hotel,656.94,-656.94,\N,C,N
CC11,Y,X,XX,1996-11-06,    ,18,Rent-A-Car,205.16,-205.16,\N,C,N
SAV01,Y,X,XX,1996-11-13,    ,702,--- Transfer ---,-3000.00,3000.00,\N,W,N
LOAN01,Y,X,XX,1996-11-13,3417,    ,--- Payment ---,-283.65,283.65,\N,P,N
LOAN01,Y,X,XX,1996-11-13,    ,    ,--- Interest Charge ---,30.69,-30.69,\N,P,N
CC11,Y,E7,CO,1996-11-14,    ,21,Home Builder's Warehouse,70.96,70.96,\N,C,N
SAV03,Y,A,II,1996-11-25,    ,    ,*** Interest ***,82.25,-82.25,\N,D,N
SAV02,Y,A,II,1996-11-25,    ,    ,*** Interest ***,57.96,-57.96,\N,D,N
SAV01,Y,A,II,1996-11-25,    ,    ,*** Interest ***,48.02,-48.02,\N,D,N
CC01,Y,E5,DE,1996-11-26,    ,130,Richard Hurtz D.D.S,398.50,398.50,\N,C,Y
LOAN02,Y,X,XX,1996-12-01,    ,    ,--- Interest Charge ---,552.47,-552.47,\N,C,N
LOAN02,Y,X,XX,1996-12-01,3428,    ,--- Payment ---,-760.38,760.38,\N,P,N
CC11,Y,INT,CINT,1996-12-10,    ,    ,--- Interest Charge ---,53.24,53.24,\N,W,N
CC11,Y,X,XX,1996-12-11,    ,24,Major Airline,243.60,-243.60,\N,C,N
CC11,Y,X,XX,1996-12-12,3432,    ,--- Payment ---,-1000.00,1000.00,\N,P,N
CC11,Y,E7,CO,1996-12-13,    ,22,Stain-Master Cleaners,189.00,189.00,\N,C,N
LOAN01,Y,X,XX,1996-12-13,    ,    ,--- Interest Charge ---,25.23,-25.23,\N,P,N
LOAN01,Y,X,XX,1996-12-13,3430,    ,--- Payment ---,-283.65,283.65,\N,P,N
CC11,Y,E6,CL,1996-12-16,    ,23,PayMore Shoes,30.49,30.49,\N,C,N
SAV03,Y,A,II,1996-12-26,    ,    ,*** Interest ***,83.62,-83.62,\N,D,N
SAV02,Y,A,II,1996-12-26,    ,    ,*** Interest ***,56.42,-56.42,\N,D,N
SAV01,Y,A,II,1996-12-26,    ,    ,*** Interest ***,46.36,-46.36,\N,D,N
CHK01,N,E1,PH,1997-01-01,     ,     ,Cellular Phone Carriers,-35.00,35.00,\N,C,N
CC11,Y,X,XX,1997-01-01,3442,    ,--- Payment ---,-150.00,150.00,\N,P,N
LOAN02,Y,X,XX,1997-01-01,    ,    ,--- Interest Charge ---,551.43,-551.43,\N,C,N
LOAN02,Y,X,XX,1997-01-01,3443,    ,--- Payment ---,-760.38,760.38,\N,P,N
CC11,Y,E6,CL,1997-01-02,    ,24,R.T. Brown's,57.22,57.22,"Back Pack, Skirt, Belt",C,N
SAV01,Y,X,XX,1997-01-09,    ,8086,--- Transfer ---,-400.00,400.00,\N,W,N
CC01,Y,X,XX,1997-01-11,3448,    ,Split Payment from 1st National Checking,-398.50,398.50,\N,P,N
CC11,Y,INT,CINT,1997-01-11,    ,    ,--- Interest Charge ---,24.36,24.36,\N,W,N
LOAN01,Y,X,XX,1997-01-13,    ,    ,--- Interest Charge ---,23.71,-23.71,\N,P,N
LOAN01,Y,X,XX,1997-01-13,3449,    ,--- Payment ---,-283.65,283.65,\N,P,N
SAV03,Y,A,II,1997-01-26,    ,    ,*** Interest ***,84.52,-84.52,\N,D,N
SAV02,Y,A,II,1997-01-26,    ,    ,*** Interest ***,58.60,-58.60,\N,D,N
SAV01,Y,A,II,1997-01-26,    ,    ,*** Interest ***,55.16,-55.16,\N,D,N
LOAN02,Y,X,XX,1997-02-01,    ,    ,--- Interest Charge ---,550.38,-550.38,\N,C,N
LOAN02,Y,X,XX,1997-02-01,3461,    ,--- Payment ---,-760.38,760.38,\N,P,N
SAV01,Y,X,XX,1997-02-09,    ,7271,--- Transfer ---,-250.00,250.00,\N,W,N
SAV01,Y,X,XX,1997-02-09,    ,7270,--- Deposit ---,741.25,-741.25,\N,D,N
CC11,Y,X,XX,1997-02-13,3458,    ,--- Payment ---,-100.00,100.00,\N,P,N
LOAN01,Y,X,XX,1997-02-13,    ,    ,--- Interest Charge ---,23.81,-23.81,\N,P,N
LOAN01,Y,X,XX,1997-02-13,3457,    ,--- Payment ---,-283.65,283.65,\N,P,N
SAV03,Y,A,II,1997-02-25,    ,    ,*** Interest ***,85.47,-85.47,\N,D,N
SAV01,Y,A,II,1997-02-25,    ,    ,*** Interest ***,54.00,-54.00,\N,D,N
SAV02,Y,A,II,1997-02-26,    ,    ,*** Interest ***,57.06,-57.06,\N,D,N
LOAN02,Y,X,XX,1997-03-01,    ,    ,--- Interest Charge ---,549.33,-549.33,\N,C,N
LOAN02,Y,X,XX,1997-03-01,3466,    ,--- Payment ---,-683.00,683.00,\N,P,N
LOAN01,Y,X,XX,1997-03-01,     ,    ,--- Interest Charge ---,31.33,-31.33,\N,P,N
SAV03,Y,A,II,1997-03-25,    ,    ,*** Interest ***,86.98,-86.98,\N,D,N
SAV02,Y,A,II,1997-03-25,    ,    ,*** Interest ***,59.28,-59.28,\N,D,N
SAV01,Y,A,II,1997-03-25,    ,    ,*** Interest ***,47.80,-47.80,\N,D,N
CHK01,Y,X,XX,1997-04-01,3484,    ,1st National MasterCard,-1200.00,1200.00,\N,C,N
CHK01,Y,E1,PH,1997-04-01,3483,    ,Cellular Phone Carriers,-40.25,40.25,\N,C,N
CHK01,Y,E1,PH,1997-04-01,3482,    ,Reach Out Telephone,-40.20,40.20,\N,C,N
CHK01,Y,E1,GH,1997-04-01,3481,    ,Stay-Warm Gas Company,-22.87,22.87,\N,C,N
CHK01,Y,E1,EC,1997-04-01,3480,    ,Bright Electric Light Plant,-92.28,92.28,\N,C,N
CHK01,Y,E1,CONDO,1997-04-01,3478,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1997-04-01,3477,    ,Pay-Me-First Mortgage Corp.,-822.62,822.62,\N,C,N
CHK01,Y,X,XX,1997-04-01,    ,SELT,CompuServe,-18.42,18.42,\N,C,N
LOAN02,Y,X,XX,1997-04-01,    ,    ,--- Interest Charge ---,548.66,-548.66,\N,C,N
LOAN02,Y,X,XX,1997-04-01,3477,    ,--- Payment ---,-683.00,683.00,\N,P,N
CHK01,Y,E4,CA,1997-04-01,    ,656,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E3,BC,1997-04-01,    ,656,Bank Service Fee,-1.50,1.50,\N,W,N
CHK01,Y,E7,CO,1997-04-02,    ,SELT,The Greenery Nursery,-21.35,21.35,\N,C,N
CHK01,Y,E6,CL,1997-04-02,    ,SELT,R.T. Brown's,-26.18,26.18,\N,C,N
CHK01,Y,E7,HG,1997-04-03,    ,SELT,Home Builder's Warehouse,-26.54,26.54,\N,C,N
CHK01,Y,E8,GF,1997-04-04,    ,SELT,Little Gift Shop,-10.24,10.24,\N,C,N
CHK01,Y,E6,ET,1997-04-04,    ,SELT,Little Prof. Book Center,-11.53,11.53,\N,C,N
CHK01,Y,E4,CA,1997-04-05,    ,SELT,Come & Shop,-82.95,82.95,\N,C,N
CHK01,Y,E8,GF,1997-04-06,    ,SELT,Little Gift Shop,-15.49,15.49,\N,C,N
CHK01,Y,E4,GA,1997-04-06,    ,SELT,Pump-It Gas,-20.15,20.15,\N,C,N
CHK01,Y,E4,CA,1997-04-08,    ,6511,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1997-04-09,    ,SELT,Pump-It Gas,-14.07,14.07,\N,C,N
CHK01,Y,E4,FO,1997-04-09,    ,SELT,P&Q's Market,-41.42,41.42,\N,C,N
CHK01,Y,E4,GA,1997-04-10,    ,SELT,Pump-It Gas,-14.19,14.19,\N,C,N
CHK01,Y,E4,FO,1997-04-14,    ,SELT,P&Q's Market,-30.39,30.39,\N,C,N
CHK01,Y,A,IS,1997-04-15,    ,PAYR,---- Deposit ----,1478.04,-1478.04,\N,D,N
CHK01,Y,E1,AI,1997-04-15,    ,AUTO,Fender-Bender Auto Insurance,-126.20,126.20,\N,C,N
CHK01,Y,E4,CA,1997-04-15,    ,8379,---- Withdrawal ----,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1997-04-16,    ,SELT,P&Q's Market,-12.39,12.39,\N,C,N
CHK01,Y,X,XX,1997-04-16,    ,SELT,The Aegean Restaurant,-32.04,32.04,Dinner with Bob,C,N
CHK01,Y,E4,GA,1997-04-17,    ,SELT,Pump-It Gas,-13.88,13.88,\N,C,N
CHK01,Y,E4,FO,1997-04-18,    ,SELT,P&Q's Market,-15.24,15.24,\N,C,N
CHK01,Y,E4,FO,1997-04-20,    ,SELT,P&Q's Market,-74.69,74.69,\N,C,N
CHK01,Y,E4,CA,1997-04-21,    ,699,---- Withdrawal ----,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1997-04-22,    ,SELT,Pump-It Gas,-17.30,17.30,\N,C,N
CC04,N,E6,CL,1997-04-23,    ,C015,Jacket,26.25,26.25,\N,C,N
CHK01,Y,E4,CA,1997-04-23,    ,1580,---- Withdrawal ----,-60.00,60.00,\N,W,N
CHK01,Y,E6,CL,1997-04-25,3486,    ,Stain-Master Cleaners,-6.85,6.85,\N,C,N
SAV03,Y,A,II,1997-04-26,    ,    ,*** Interest ***,88.12,-88.12,\N,D,N
SAV02,Y,A,II,1997-04-06,    ,    ,*** Interest ***,59.62,-59.62,\N,D,N
CHK01,Y,A,II,1997-04-26,    ,    ,*** Interest ***,1.90,-1.90,\N,D,N
SAV01,Y,A,II,1997-04-26,    ,    ,*** Interest ***,11.27,-11.27,\N,D,N
CHK01,N,E4,GA,1997-04-28,    ,SELT,Pump-It Gas,-19.27,19.27,\N,C,N
CHK01,N,E4,CA,1997-04-28,    ,2234,---- Withdrawal ----,-60.00,60.00,\N,W,N
CHK01,N,A,IS,1997-04-30,    ,PAYR,---- Deposit ----,1478.05,-1478.05,\N,D,N
CHK01,N,E4,FO,1997-05-01,    ,SELT,P&Q's Market,-32.47,32.47,\N,C,N
CHK01,N,E1,PH,1997-05-01,3497,    ,Cellular Phone Carriers,-48.55,48.55,\N,C,N
CHK01,N,E1,CONDO,1997-05-01,3498,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,N,E1,MG,1997-05-01,3495,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,N,E1,WS,1997-05-01,3494,    ,Water/Sewer Dept.,-62.73,62.73,\N,C,N
CHK01,N,E1,GH,1997-05-01,3491,    ,Stay-Warm Gas Company,-29.33,29.33,\N,C,N
CHK01,N,X,XX,1997-05-01,3490,    ,Just Dresses,-22.07,22.07,\N,C,N
CHK01,N,X,XX,1997-05-01,3489,    ,1st National MasterCard,-314.58,314.58,\N,C,N
CHK01,N,E1,PH,1997-05-01,3488,    ,Reach Out Telephone,-50.56,50.56,\N,C,N
LOAN02,Y,X,XX,1997-05-01,    ,    ,--- Interest Charge ---,547.99,-547.99,\N,C,N
LOAN02,Y,X,XX,1997-05-01,3495,    ,--- Payment ---,-760.38,760.38,\N,P,N
CHK01,N,E4,CA,1997-05-03,    ,4028,---- Withdrawal ----,-60.00,60.00,\N,W,N
CHK01,N,X,XX,1997-05-03,    ,4027,---- Deposit ----,102.76,-102.76,Expense Re-imbursement,D,N
CHK01,N,E4,GA,1997-05-04,    ,SELT,Pump-It Gas,-16.98,16.98,\N,C,N
CHK01,N,X,XX,1997-05-05,     ,SELT,Major Department Store,-26.25,26.25,\N,C,N
CHK01,N,E4,FO,1997-05-06,    ,SELT,P&Q's Market,-45.20,45.20,\N,C,N
CHK01,N,E6,ET,1997-05-07,    ,SELT,Upscale Restaurant,-14.82,14.82,\N,C,N
CHK01,N,E8,GF,1997-05-07,    ,SELT,Musak Store,-11.53,11.53,\N,C,N
CHK01,N,E8,GF,1997-05-07,    ,SELT,Discount Warehouse,-18.73,18.73,\N,C,N
CHK01,N,E1,AI,1997-05-15,    ,AUTO,Fender-Bender Auto Insurance,-129.00,129.00,\N,C,N
LOAN02,Y,X,XX,1997-06-01,    ,    ,--- Interest Charge ---,545.09,-545.09,\N,C,N
\.

COPY check_history (account_code, balance_type, exp_category1, exp_category2, posting_date, check_number, trans_number, description, trans_amount, exp_amount, memo_fld, post_type, tax_exempt) FROM STDIN WITH (FORMAT csv, NULL '\N');
CHK01,Y,E6,CL,1995-07-02,    ,SELT,R.T. Brown's,-18.48,18.48,\N,C,N
CHK01,Y,E7,CO,1995-07-02,    ,SELT,U-Save-With-Us,-49.34,49.34,\N,C,N
CHK01,Y,E1,MG,1995-07-07,    ,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,PH,1995-07-07,    ,    ,Cellular Phone Carriers,-77.37,77.37,\N,C,N
CHK01,Y,E4,FO,1995-07-07,    ,SELT,Come & Shop,-113.32,113.32,\N,C,N
CHK01,Y,E4,GA,1995-07-07,    ,SELT,Pump-It Gas,-8.83,8.83,\N,C,N
CHK01,Y,E1,PH,1995-07-07,    ,    ,Reach Out Telephone,-28.82,28.82,\N,C,N
CHK01,Y,E4,CA,1995-07-07,    ,853,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E1,CONDO,1995-07-07,    ,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E6,CL,1995-07-07,    ,SELT,Fashion World,-48.00,48.00,\N,C,N
CHK01,Y,E3,BC,1995-07-07,    ,853,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E1,AI,1995-07-07,    ,    ,Fender-Bender Auto Insurance,-257.25,257.25,\N,C,N
CHK01,Y,E1,EC,1995-07-07,    ,    ,Bright Electric Light Plant,-57.60,57.60,\N,C,N
CHK01,Y,E1,AU,1995-07-07,    ,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E6,ET,1995-07-07,    ,SELT,The Book Store,-11.54,11.54,\N,C,N
CHK01,Y,E1,GH,1995-07-10,3218,    ,Stay-Warm Gas Company,-136.89,136.89,\N,C,N
CHK01,Y,E4,CA,1995-07-12,    ,853,--- Withdrawal ---,-40.00,40.00,\N,C,N
CHK01,Y,A,II,1995-07-12,    ,    ,*** Interest ***,1.87,-1.87,\N,C,N
CHK01,Y,E3,BC,1995-07-12,    ,853,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,A,IS,1995-07-14,    ,PAYR,*** Deposit ***,1613.44,-1613.44,\N,C,N
CHK01,Y,E4,CA,1995-07-15,    ,91,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E3,BC,1995-07-15,    ,91,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,GA,1995-07-16,    ,SELT,Pump-It Gas,-17.32,17.32,\N,C,N
CHK01,Y,E7,AR,1995-07-17,    ,SELT,Lubes-R-Us,-44.00,44.00,\N,C,N
CHK01,Y,E8,CH,1995-07-17,3219,    ,Local Police Union,-10.00,10.00,\N,C,Y
CHK01,Y,E3,BC,1995-07-20,    ,7747,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,CA,1995-07-20,    ,7747,--- Withdrawal ---,-50.00,50.00,\N,C,N
CHK01,Y,E6,CL,1995-07-20,3221,    ,Stain-Master Cleaners,-12.95,12.95,\N,C,N
CHK01,Y,E4,GA,1995-07-25,    ,SELT,Pump-It Gas,-16.60,16.60,\N,C,N
CHK01,Y,E6,CL,1995-07-26,    ,SELT,Lucky You Fashion,-19.99,19.99,\N,C,N
CHK01,Y,E4,CA,1995-07-27,    ,763,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E3,BC,1995-07-27,    ,763,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,A,IS,1995-07-30,    ,PAYR,*** Deposit ***,1524.29,-1524.29,\N,C,N
CHK01,Y,E4,GA,1995-07-31,    ,SELT,Pump-It Gas,-16.82,16.82,\N,C,N
CHK01,Y,E1,CONDO,1995-08-01,3227,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,AU,1995-08-01,3223,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,GH,1995-08-01,3229,    ,Stay-Warm Gas Company,-176.16,176.16,\N,C,N
CHK01,Y,E1,PH,1995-08-01,3225,    ,Cellular Phone Carriers,-72.49,72.49,\N,C,N
CHK01,Y,X,XX,1995-08-01,3230,    ,1st National MasterCard,-340.53,340.53,\N,C,N
CHK01,Y,E5,ME,1995-08-01,3231,    ,Blood Analysis Labs,-221.54,221.54,\N,C,Y
CHK01,Y,E1,PH,1995-08-01,3224,    ,Reach Out Telephone,-29.03,29.03,\N,C,N
CHK01,Y,E1,EC,1995-08-01,3222,    ,Bright Electric Light Plant,-66.98,66.98,\N,C,N
CHK01,Y,E1,MG,1995-08-01,3226,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E7,BS,1995-08-03,    ,SELT,Software King,-41.99,41.99,\N,C,Y
CHK01,Y,E4,FO,1995-08-04,    ,SELT,Come & Shop,-143.49,143.49,\N,C,N
CHK01,Y,E4,GA,1995-08-04,    ,SELT,Pump-It Gas,-14.60,14.60,\N,C,N
CHK01,Y,A,II,1995-08-10,    ,    ,*** Interest ***,1.27,-1.27,\N,C,N
CHK01,Y,E4,GA,1995-08-11,    ,SELT,Pump-It Gas,-10.40,10.40,\N,C,N
CHK01,Y,E8,CH,1995-08-11,3232,    ,YMCA,-10.00,10.00,\N,C,Y
CHK01,Y,E6,ET,1995-08-12,    ,SELT,The Book Store,-34.86,34.86,\N,C,N
CHK01,Y,E6,CL,1995-08-13,    ,SELT,Lucky You Fashion,-24.99,24.99,\N,C,N
CHK01,Y,E4,GA,1995-08-13,    ,SELT,Pump-It Gas,-12.00,12.00,\N,C,N
CHK01,Y,E6,CL,1995-08-13,    ,SELT,Armando's,-41.95,41.95,\N,C,N
CHK01,Y,X,XX,1995-08-14,    ,4963,*** Deposit ***,1090.00,-1090.00,\N,C,N
CHK01,Y,A,IS,1995-08-15,    ,PAYR,*** Deposit ***,1568.86,-1568.86,\N,C,N
CHK01,Y,E4,GA,1995-08-17,    ,SELT,Pump-It Gas,-14.00,14.00,\N,C,N
CHK01,Y,E6,CL,1995-08-18,    ,SELT,R.T. Brown's,-60.98,60.98,\N,C,N
CHK01,Y,E6,ET,1995-08-20,    ,SELT,Millworks Restaurant,-28.06,28.06,\N,C,N
CHK01,Y,E6,ET,1995-08-20,    ,SELT,Millworks Restaurant,-12.58,12.58,\N,C,N
CHK01,Y,E4,GA,1995-08-22,    ,SELT,Pump-It Gas,-10.40,10.40,\N,C,N
CHK01,Y,E4,FO,1995-08-24,    ,SELT,Come & Shop,-75.86,75.86,\N,C,N
CHK01,Y,E4,FO,1995-08-26,    ,SELT,Come & Shop,-50.82,50.82,\N,C,N
CHK01,Y,E4,CA,1995-08-27,    ,3545,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E7,BS,1995-08-27,    ,SELT,Software King,-26.20,26.20,\N,C,Y
CHK01,Y,E4,GA,1995-08-27,    ,SELT,Pump-It Gas,-18.77,18.77,\N,C,N
CHK01,Y,E3,BC,1995-08-27,    ,3545,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,A,IS,1995-08-28,    ,PAYR,*** Deposit ***,1568.87,-1568.87,\N,C,N
CHK01,Y,E1,EC,1995-09-01,3237,    ,Bright Electric Light Plant,-64.30,64.30,\N,C,N
CHK01,Y,E1,AI,1995-09-01,3238,    ,Fender-Bender Auto Insurance,-375.05,375.05,\N,C,N
CHK01,Y,E1,CONDO,1995-09-01,3234,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,X,XX,1995-09-01,3236,    ,1st National MasterCard,-1070.95,1070.95,\N,C,N
CHK01,Y,E1,AU,1995-09-01,3240,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,MG,1995-09-01,3223,    ,Pay-Me-First Mortgage Corp.,-786.00,786.00,\N,C,N
CHK01,Y,E4,GA,1995-09-03,    ,SELT,Pump-It Gas,-10.00,10.00,\N,C,N
CHK01,Y,E3,BC,1995-09-03,    ,9220,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,CA,1995-09-03,    ,9220,--- Withdrawal ---,-50.00,50.00,\N,C,N
CHK01,Y,E3,BC,1995-09-05,    ,4077,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E7,CO,1995-09-05,    ,SELT,Home Builder's Warehouse,-15.06,15.06,\N,C,N
CHK01,Y,E6,CL,1995-09-05,    ,SELT,R.T. Brown's,-65.08,65.08,\N,C,N
CHK01,Y,E7,CO,1995-09-05,    ,SELT,Home Builder's Warehouse,-44.66,44.66,\N,C,N
CHK01,Y,E4,CA,1995-09-05,    ,4077,--- Withdrawal ---,-70.00,70.00,\N,C,N
CHK01,Y,E1,WS,1995-09-07,3241,    ,Water/Sewer Dept.,-62.30,62.30,\N,C,N
CHK01,Y,E1,GH,1995-09-07,3244,    ,Stay-Warm Gas Company,-173.09,173.09,\N,C,N
CHK01,Y,E1,PH,1995-09-07,3243,    ,Cellular Phone Carriers,-64.91,64.91,\N,C,N
CHK01,Y,E3,AF,1995-09-07,3245,    ,MyTown - Excise,-163.75,163.75,\N,C,N
CHK01,Y,E1,PH,1995-09-07,3242,    ,Reach Out Telephone,-33.21,33.21,\N,C,N
CHK01,Y,E4,GA,1995-09-10,    ,SELT,Pump-It Gas,-14.63,14.63,\N,C,N
CHK01,Y,A,II,1995-09-11,    ,    ,*** Interest ***,1.74,-1.74,\N,C,N
CHK01,Y,E6,CL,1995-09-13,    ,SELT,Lady Luck Lingerie,-32.50,32.50,\N,C,N
CHK01,Y,E9,BE,1995-09-13,    ,SELT,It's You Hair Salon,-23.00,23.00,\N,C,N
CHK01,Y,E6,ET,1995-09-14,    ,SELT,Musak & You,-18.89,18.89,\N,C,N
CHK01,Y,A,IS,1995-09-15,    ,PAYR,*** Deposit ***,1511.70,-1511.70,\N,C,N
CHK01,Y,E4,GA,1995-09-15,    ,SELT,Pump-It Gas,-10.16,10.16,\N,C,N
CHK01,Y,E6,ET,1995-09-15,    ,SELT,Yangize Restaurant,-27.00,27.00,\N,C,N
CHK01,Y,E7,PT,1995-09-17,3247,    ,Bow-Wow Animal Hospital,-63.20,63.20,\N,C,N
CHK01,Y,E3,FTAX,1995-09-17,    ,9344,*** Deposit ***,245.66,-245.66,\N,C,N
CHK01,Y,E4,GA,1995-09-18,    ,SELT,Pump-It Gas,-10.34,10.34,\N,C,N
CHK01,Y,E6,CL,1995-09-20,    ,SELT,U-Save-With-Us,-14.47,14.47,\N,C,N
CHK01,Y,E6,CL,1995-09-20,    ,SELT,24K Jewelers,-35.49,35.49,\N,C,N
CHK01,Y,E4,GA,1995-09-22,    ,SELT,Pump-It Gas,-15.49,15.49,\N,C,N
CC02,Y,E6,CL,1995-09-26,    ,    ,Just Dresses,76.48,76.48,\N,C,N
CHK01,Y,E7,CO,1995-09-26,    ,SELT,Home Builder's Warehouse,-35.50,35.50,\N,C,N
CHK01,Y,E4,CA,1995-09-26,    ,1570,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E6,CL,1995-09-26,    ,SELT,Fashion World,-39.99,39.99,\N,C,N
CHK01,Y,E4,GA,1995-09-28,    ,SELT,Pump-It Gas,-10.41,10.41,\N,C,N
CHK01,Y,E4,CA,1995-09-29,    ,2266,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,A,IS,1995-09-30,    ,PAYR,*** Deposit ***,1511.70,-1511.70,\N,C,N
CHK01,Y,E4,GA,1995-09-30,    ,SELT,Pump-It Gas,-10.46,10.46,\N,C,N
CHK01,Y,E1,PH,1995-10-01,3261,    ,Cellular Phone Carriers,-67.19,67.19,\N,C,N
CHK01,Y,E5,ME,1995-10-01,3256,    ,Fix-em-up Medical Center,-33.60,33.60,\N,C,Y
CHK01,Y,E1,PH,1995-10-01,3252,    ,Reach Out Telephone,-37.05,37.05,\N,C,N
CHK01,Y,E1,CONDO,1995-10-01,3257,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1995-10-01,3249,    ,Pay-Me-First Mortgage Corp.,-786.00,786.00,\N,C,N
CHK01,Y,E1,EC,1995-10-01,3255,    ,Bright Electric Light Plant,-57.58,57.58,\N,C,N
CHK01,Y,E7,AR,1995-10-02,    ,SELT,Lubes-R-Us,-64.30,64.30,\N,C,N
CHK01,Y,E1,GH,1995-10-04,3262,    ,Stay-Warm Gas Company,-140.74,140.74,\N,C,N
CHK01,Y,E4,GA,1995-10-04,    ,SELT,Pump-It Gas,-13.53,13.53,\N,C,N
CHK01,Y,E4,CA,1995-10-05,    ,3984,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E4,GA,1995-10-08,    ,SELT,Pump-It Gas,-10.47,10.47,\N,C,N
CHK01,Y,E4,CA,1995-10-09,    ,5067,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E7,BS,1995-10-09,    ,SELT,Software King,-15.74,15.74,\N,C,N
CHK01,Y,E6,CL,1995-10-10,    ,SELT,Fashion World,-23.00,23.00,\N,C,N
CHK01,Y,E7,CO,1995-10-10,    ,SELT,The Greenery Nursery,-12.47,12.47,\N,C,N
CHK01,Y,E4,GA,1995-10-11,    ,SELT,Pump-It Gas,-10.44,10.44,\N,C,N
CHK01,Y,E6,ET,1995-10-13,    ,SELT,Good Italian Restaurant,-86.43,86.43,\N,C,N
CHK01,Y,A,II,1995-10-13,    ,    ,*** Interest ***,1.50,-1.50,\N,C,N
CHK01,Y,E7,IE,1995-10-13,    ,    ,Check It Out,-18.25,18.25,\N,C,Y
CHK01,Y,E1,AU,1995-10-13,3250,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,A,IS,1995-10-15,    ,PAYR,*** Deposit ***,1511.69,-1511.69,\N,C,N
CHK01,Y,E3,STAX,1995-10-15,3259,    ,State Taxes,-142.00,142.00,\N,C,Y
CHK01,Y,E3,FTAX,1995-10-15,3260,    ,Internal Revenue Service,-289.00,289.00,\N,C,N
CHK01,Y,E4,GA,1995-10-17,    ,SELT,Pump-It Gas,-13.50,13.50,\N,C,N
CHK01,Y,E7,HG,1995-10-17,    ,SELT,Home Builder's Warehouse,-49.54,49.54,\N,C,N
CHK01,Y,E3,AF,1995-10-18,3265,    ,Registry of Motor Vehicles,-30.00,30.00,\N,C,N
CHK01,Y,E4,CA,1995-10-19,    ,7573,--- Withdrawal ---,-40.00,40.00,\N,C,N
CHK01,Y,E4,CA,1995-10-21,    ,8070,--- Withdrawal ---,-40.00,40.00,\N,C,N
CHK01,Y,E4,GA,1995-10-22,    ,SELT,Pump-It Gas,-10.50,10.50,\N,C,N
CHK01,Y,E3,BC,1995-10-23,    ,6178,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,CA,1995-10-23,    ,6178,--- Withdrawal ---,-100.00,100.00,\N,C,N
CC02,Y,X,XX,1995-10-25,3266,    ,--- Payment ---,-76.48,76.48,\N,P,N
CHK01,Y,A,IO,1995-10-25,    ,9298,*** Deposit ***,105.20,-105.20,\N,C,N
CHK01,Y,E6,CL,1995-10-25,3266,    ,Just Dresses,-76.48,76.48,\N,C,N
CHK01,Y,E5,ME,1995-10-26,3268,    ,Ronald Sayah M.D.,-131.50,131.50,\N,C,Y
CHK01,Y,E5,ME,1995-10-26,3269,    ,Fix-em-up Medical Center,-44.60,44.60,\N,C,Y
CHK01,Y,E8,CH,1995-10-26,3270,    ,American Cancer Society,-5.00,5.00,\N,C,Y
CHK01,Y,E3,BC,1995-10-27,    ,9206,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,CA,1995-10-27,    ,9206,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E4,GA,1995-10-28,    ,SELT,Pump-It Gas,-15.00,15.00,\N,C,N
CHK01,Y,A,IS,1995-10-30,    ,PAYR,*** Deposit ***,1511.70,-1511.70,\N,C,N
CHK01,Y,E3,BC,1995-10-30,    ,9507,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,CA,1995-10-30,    ,9507,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E1,PH,1995-11-01,3274,    ,Reach Out Telephone,-33.11,33.11,\N,C,N
CHK01,Y,E1,GH,1995-11-01,3276,    ,Stay-Warm Gas Company,-88.48,88.48,\N,C,N
CHK01,Y,E1,AU,1995-11-01,3273,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,MG,1995-11-01,3272,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,CONDO,1995-11-01,3275,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,PH,1995-11-01,3277,    ,Cellular Phone Carriers,-66.31,66.31,\N,C,N
CHK01,Y,E1,EC,1995-11-01,3271,    ,Bright Electric Light Plant,-56.09,56.09,\N,C,N
CHK01,Y,E4,GA,1995-11-03,    ,SELT,Pump-It Gas,-14.00,14.00,\N,C,N
CHK01,Y,E6,CL,1995-11-03,    ,SELT,"Shoes, Shoes, Shoes",-24.96,24.96,\N,C,N
CC02,Y,E6,CL,1995-11-07,    ,    ,Just Dresses,66.97,66.97,\N,C,N
CHK01,Y,E4,CA,1995-11-07,    ,2247,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E5,ME,1995-11-07,3278,    ,Fix-em-up Medical Center,-47.20,47.20,\N,C,Y
CHK01,Y,E4,GA,1995-11-10,    ,SELT,Pump-It Gas,-14.00,14.00,\N,C,N
CHK01,Y,E6,CL,1995-11-10,    ,SELT,Lucky You Fashion,-19.99,19.99,\N,C,N
CHK01,Y,E4,CA,1995-11-10,    ,2972,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,A,IO,1995-11-11,    ,3238,*** Deposit ***,893.00,-893.00,\N,C,N
CHK01,Y,A,II,1995-11-12,    ,    ,*** Interest ***,1.53,-1.53,\N,C,N
CHK01,Y,E7,AR,1995-11-14,    ,SELT,Muffler/Brake Repair,-196.29,196.29,\N,C,N
CHK01,Y,E4,CA,1995-11-14,    ,873,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E3,BC,1995-11-14,    ,873,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E6,CL,1995-11-14,    ,SELT,Fashion World,-49.80,49.80,\N,C,N
CHK01,Y,E9,BE,1995-11-15,    ,SELT,It's You Hair Salon,-23.00,23.00,\N,C,N
CHK01,Y,E4,CA,1995-11-15,    ,4514,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E6,CL,1995-11-15,    ,SELT,R.T. Brown's,-12.99,12.99,\N,C,N
CHK01,Y,A,IS,1995-11-15,    ,PAYR,*** Deposit ***,1511.69,-1511.69,\N,C,N
CHK01,Y,E4,GA,1995-11-15,    ,SELT,Pump-It Gas,-14.01,14.01,\N,C,N
CHK01,Y,E7,HG,1995-11-15,    ,SELT,Rondell's Department,-91.89,91.89,\N,C,N
CHK01,Y,E8,CH,1995-11-16,3279,    ,Magazine Marketing,-19.95,19.95,\N,C,Y
CHK01,Y,E6,CL,1995-11-17,    ,SELT,Fashion World,-81.00,81.00,\N,C,N
CHK01,Y,E4,CA,1995-11-18,    ,2787,--- Withdrawal ---,-200.00,200.00,\N,C,N
CHK01,Y,E4,GA,1995-11-18,    ,SELT,Pump-It Gas,-14.42,14.42,\N,C,N
CHK01,Y,E3,BC,1995-11-27,    ,2229,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,CA,1995-11-27,    ,2229,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E7,CO,1995-11-28,    ,SELT,Home Builder's Warehouse,-31.66,31.66,\N,C,N
CHK01,Y,E7,CO,1995-11-28,    ,SELT,Home Builder's Warehouse,-28.60,28.60,\N,C,N
CHK01,Y,E7,HG,1995-11-28,    ,SELT,Bath Merchants,-60.87,60.87,\N,C,N
CHK01,Y,E7,HG,1995-11-29,    ,SELT,Discount Warehouse,-23.98,23.98,\N,C,N
CHK01,Y,A,IS,1995-11-30,    ,PAYR,*** Deposit ***,1511.70,-1511.70,\N,C,N
CHK01,Y,E4,CA,1995-11-30,    ,8502,--- Withdrawal ---,-200.00,200.00,\N,C,N
CHK01,Y,E1,CONDO,1995-12-01,3287,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E4,FO,1995-12-01,    ,SELT,Come & Shop,-15.59,15.59,\N,C,N
CHK01,Y,E1,PH,1995-12-01,3290,    ,Cellular Phone Carriers,-32.18,32.18,\N,C,N
CHK01,Y,E1,GH,1995-12-01,3286,    ,Stay-Warm Gas Company,-31.98,31.98,\N,C,N
CHK01,Y,E7,HG,1995-12-01,    ,SELT,Things-R-Us,-25.16,25.16,\N,C,N
CHK01,Y,E1,PH,1995-12-01,3282,    ,Reach Out Telephone,-30.72,30.72,\N,C,N
CHK01,Y,E1,AI,1995-12-01,3281,    ,Fender-Bender Auto Insurance,-629.47,629.47,\N,C,N
CHK01,Y,E1,EC,1995-12-01,3283,    ,Bright Electric Light Plant,-50.12,50.12,\N,C,N
CHK01,Y,X,XX,1995-12-01,3288,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E7,HG,1995-12-01,    ,SELT,U-Save-With-Us,-22.28,22.28,\N,C,N
CHK01,Y,E1,MG,1995-12-01,3284,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,AU,1995-12-01,3285,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,X,XX,1995-12-01,3289,    ,1st National MasterCard,-336.74,336.74,\N,C,N
CHK01,Y,E4,GA,1995-12-02,    ,SELT,Pump-It Gas,-13.35,13.35,\N,C,N
CC02,Y,E6,CL,1995-12-03,    ,    ,Just Dresses,14.99,14.99,\N,C,N
CHK01,Y,E7,HG,1995-12-05,    ,SELT,Rondell's Department,-15.74,15.74,\N,C,N
CHK01,Y,E4,CA,1995-12-05,    ,9984,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E4,CA,1995-12-10,    ,1423,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E4,GA,1995-12-10,    ,SELT,Pump-It Gas,-15.00,15.00,\N,C,N
CHK01,Y,E4,CA,1995-12-11,    ,3724,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E3,BC,1995-12-11,    ,3724,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E4,GA,1995-12-12,    ,SELT,Pump-It Gas,-6.41,6.41,\N,C,N
CHK01,Y,E1,WS,1995-12-13,3292,    ,Water/Sewer Dept.,-56.71,56.71,\N,C,N
CHK01,Y,A,II,1995-12-14,    ,    ,*** Interest ***,1.72,-1.72,\N,C,N
CHK01,Y,E5,ME,1995-12-15,3293,    ,"Arthur Jones, M.D.",-100.00,100.00,\N,C,Y
CHK01,Y,A,IS,1995-12-15,    ,PAYR,*** Deposit ***,1511.70,-1511.70,\N,C,N
CHK01,Y,E4,GA,1995-12-16,    ,SELT,Pump-It Gas,-17.00,17.00,\N,C,N
CHK01,Y,E4,CA,1995-12-18,    ,3694,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E7,HG,1995-12-18,    ,SELT,Things-R-Us,-23.07,23.07,\N,C,N
CHK01,Y,E4,FO,1995-12-18,    ,SELT,P&Q's Market,-47.79,47.79,\N,C,N
CHK01,Y,E6,CL,1995-12-19,    ,SELT,R.T. Brown's,-24.99,24.99,\N,C,N
CHK01,Y,E4,CA,1995-12-20,    ,3990,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E4,GA,1995-12-21,    ,SELT,Pump-It Gas,-15.99,15.99,\N,C,N
CHK01,Y,E7,CO,1995-12-24,    ,SELT,Home Builder's Warehouse,-20.17,20.17,\N,C,N
CHK01,Y,E7,CO,1995-12-25,    ,SELT,Home Builder's Warehouse,-21.40,21.40,\N,C,N
CHK01,Y,E6,CL,1995-12-25,    ,SELT,Just Dresses,-17.99,17.99,\N,C,N
CHK01,Y,E4,FO,1995-12-25,    ,SELT,P&Q's Market,-68.86,68.86,\N,C,N
CHK01,Y,E4,GA,1995-12-26,    ,SELT,Pump-It Gas,-15.54,15.54,\N,C,N
CHK01,Y,X,XX,1995-12-28,    ,6411,*** Deposit ***,535.13,-535.13,\N,C,N
CHK01,Y,E4,FO,1995-12-29,    ,SELT,P&Q's Market,-58.62,58.62,\N,C,N
CHK01,Y,A,IS,1995-12-30,    ,PAYR,*** Deposit ***,1601.50,-1601.50,\N,C,N
CHK01,Y,A,IS,1995-12-30,    ,PAYR,*** Deposit ***,406.75,-406.75,\N,C,N
CHK01,Y,E1,PH,1996-01-01,3303,    ,Reach Out Telephone,-46.22,46.22,\N,C,N
CHK01,Y,E4,GA,1996-01-01,    ,SELT,Pump-It Gas,-10.11,10.11,\N,C,N
CHK01,Y,E4,FO,1996-01-01,    ,SELT,P&Q's Market,-49.07,49.07,\N,C,N
CHK01,Y,X,XX,1996-01-01,3305,    ,Just Dresses,-83.23,83.23,\N,C,N
CHK01,Y,E1,PH,1996-01-01,3301,    ,Cellular Phone Carriers,-37.27,37.27,\N,C,N
CHK01,Y,X,XX,1996-01-01,3300,    ,1st National MasterCard,-461.45,461.45,\N,C,N
CHK01,Y,X,XX,1996-01-01,3299,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E1,EC,1996-01-01,3298,    ,Bright Electric Light Plant,-53.85,53.85,\N,C,N
CHK01,Y,E1,GH,1996-01-01,3297,    ,Stay-Warm Gas Company,-29.48,29.48,\N,C,N
CHK01,Y,E1,CONDO,1996-01-01,3296,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1996-01-01,3295,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E7,PT,1996-01-02,    ,SELT,Pets for You ,-14.87,14.87,\N,C,N
CHK01,Y,E4,GA,1996-01-02,    ,SELT,Pump-It Gas,-11.50,11.50,\N,C,N
CC02,Y,INT,CINT,1996-01-02,    ,    ,--- Interest Charge ---,1.27,1.27,\N,C,Y
CC02,Y,X,XX,1996-01-02,3305,    ,--- Payment ---,-83.23,83.23,\N,P,N
CHK01,Y,E4,CA,1996-01-03,    ,7609,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E4,GA,1996-01-07,    ,SELT,Pump-It Gas,-19.00,19.00,\N,C,N
CHK01,Y,E7,HG,1996-01-07,    ,SELT,Rondell's Department,-178.47,178.47,\N,C,N
CHK01,Y,E7,HG,1996-01-08,    ,SELT,Appliance Warehouse,-178.50,178.50,\N,C,N
CHK01,Y,E7,HG,1996-01-08,    ,SELT,Rondell's Department,178.47,-178.47,\N,C,N
CHK01,Y,E6,CL,1996-01-09,    ,SELT,R.T. Brown's,-54.98,54.98,\N,C,N
CHK01,Y,E4,CA,1996-01-10,    ,9483,--- Withdrawal ---,-100.00,100.00,\N,C,N
CHK01,Y,E4,GA,1996-01-10,    ,SELT,Pump-It Gas,-15.46,15.46,\N,C,N
CHK01,Y,E7,PT,1996-01-11,    ,SELT,Pets for You ,-14.88,14.88,\N,C,N
CHK01,Y,E1,AU,1996-01-13,3302,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,A,II,1996-01-14,    ,    ,*** Interest ***,1.68,-1.68,\N,D,N
CHK01,Y,E4,GA,1996-01-14,    ,SELT,Pump-It Gas,-18.02,18.02,\N,C,N
CHK01,Y,A,IS,1996-01-15,    ,PAYR,*** Deposit ***,1385.88,-1385.88,\N,D,N
CHK01,Y,E4,FO,1996-01-15,    ,SELT,P&Q's Market,-53.34,53.34,\N,C,N
CHK01,Y,E6,ET,1996-01-15,    ,SELT,TicketMaster,-94.50,94.50,\N,C,N
CHK01,Y,E6,CL,1996-01-16,    ,SELT,Kingston's,-17.81,17.81,\N,C,N
CHK01,Y,E4,CA,1996-01-16,    ,6897,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E3,BC,1996-01-16,    ,6897,Bank Service Fee,-1.25,1.25,\N,C,N
CHK01,Y,E7,AR,1996-01-16,    ,SELT,Lubes-R-Us,-35.49,35.49,\N,C,N
CHK01,Y,E5,ME,1996-01-18,3306,    ,"Arthur Jones, M.D.",-45.00,45.00,\N,C,Y
CHK01,Y,E4,GA,1996-01-19,    ,SELT,Pump-It Gas,-10.00,10.00,\N,C,N
CHK01,Y,E7,CO,1996-01-20,3307,    ,Da Plumber,-45.00,45.00,\N,C,N
CHK01,Y,E4,FO,1996-01-20,    ,SELT,P&Q's Market,-10.00,10.00,\N,C,N
CHK01,Y,E4,CA,1996-01-21,    ,2419,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E4,GA,1996-01-21,    ,SELT,Pump-It Gas,-12.72,12.72,\N,C,N
CHK01,Y,E4,FO,1996-01-22,    ,SELT,P&Q's Market,-54.89,54.89,\N,C,N
CHK01,Y,E4,GA,1996-01-23,    ,SELT,Pump-It Gas,-11.67,11.67,\N,C,N
CHK01,Y,E6,ET,1996-01-27,    ,SELT,Good Italian Restaurant,-9.30,9.30,\N,C,N
CHK01,Y,E6,ET,1996-01-28,    ,SELT,Good Italian Restaurant,-9.88,9.88,\N,C,N
CHK01,Y,E4,CA,1996-01-28,    ,4130,--- Withdrawal ---,-20.00,20.00,\N,W,N
CHK01,Y,X,XX,1996-01-28,    ,4129,--- Transfer ---,2000.00,-2000.00,\N,D,N
CHK01,Y,X,XX,1996-01-28,3308,    ,R&R Heating,-2000.00,2000.00,\N,C,N
CHK01,Y,A,IS,1996-01-29,    ,PAYR,*** Deposit ***,1385.87,-1385.87,\N,D,N
CHK01,Y,E4,GA,1996-01-30,    ,SELT,Pump-It Gas,-17.65,17.65,\N,C,N
CHK01,Y,E4,CA,1996-01-30,    ,4431,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E4,FO,1996-01-30,    ,SELT,P&Q's Market,-52.22,52.22,\N,C,N
CHK01,Y,E6,CL,1996-01-30,    ,SELT,Major Department Store,-16.98,16.98,\N,C,N
CHK01,Y,E1,CONDO,1996-02-01,3311,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,GH,1996-02-01,3315,    ,Stay-Warm Gas Company,-26.31,26.31,\N,C,N
CHK01,Y,E1,PH,1996-02-01,3316,    ,Reach Out Telephone,-38.64,38.64,\N,C,N
CHK01,Y,E1,AU,1996-02-01,3317,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E7,CO,1996-02-01,3314,    ,Stay-Warm Gas Company,-48.00,48.00,\N,C,N
CHK01,Y,X,XX,1996-02-01,3313,    ,1st National MasterCard,-82.11,82.11,\N,C,N
CHK01,Y,E1,EC,1996-02-01,3312,    ,Bright Electric Light Plant,-76.23,76.23,\N,C,N
CHK01,Y,E1,MG,1996-02-01,3310,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,X,XX,1996-02-02,3321,    ,Home Sweet Home Condo Trust,0,0,\N,C,N
CHK01,Y,E8,GF,1996-02-02,3320,    ,Home Sweet Home Condo Trust,-50.00,50.00,\N,C,N
CHK01,Y,E1,PH,1996-02-02,3318,    ,Cellular Phone Carriers,-55.96,55.96,\N,C,N
CHK01,Y,E4,CA,1996-02-03,    ,5346,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E5,DE,1996-02-03,3322,    ,Richard Hurtz D.D.S.,-332.50,332.50,\N,C,Y
CHK01,Y,E4,GA,1996-02-03,    ,SELT,Pump-It Gas,-13.00,13.00,\N,C,N
CHK01,Y,E8,GF,1996-02-06,    ,SELT,Balloon-a-Gram,-38.85,38.85,\N,C,N
CHK01,Y,E4,FO,1996-02-06,    ,SELT,P&Q's Market,-77.83,77.83,\N,C,N
CHK01,Y,E4,CA,1996-02-07,    ,6544,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E4,GA,1996-02-08,    ,SELT,Pump-It Gas,-18.72,18.72,\N,C,N
CHK01,Y,E4,FO,1996-02-11,    ,SELT,Come & Shop,-54.92,54.92,\N,C,N
CC02,Y,E6,CL,1996-02-12,    ,    ,Just Dresses,12.99,12.99,\N,C,N
CHK01,Y,A,II,1996-02-12,    ,    ,*** Interest ***,1.92,-1.92,\N,D,N
CHK01,Y,E6,CL,1996-02-12,    ,SELT,R.T. Brown's,-21.92,21.92,\N,C,N
CHK01,Y,E3,BC,1996-02-12,    ,    ,Account Fee,-7.00,7.00,\N,C,Y
CHK01,Y,E4,FO,1996-02-13,    ,SELT,P&Q's Market,-16.24,16.24,\N,C,N
CHK01,Y,A,IS,1996-02-15,    ,PAYR,*** Deposit ***,1385.88,-1385.88,\N,D,N
CHK01,Y,E4,GA,1996-02-16,    ,SELT,Pump-It Gas,-11.86,11.86,\N,C,N
CHK01,Y,E7,HG,1996-02-20,    ,SELT,The Greenery Nursery,-18.84,18.84,\N,C,N
CHK01,Y,E4,FO,1996-02-20,    ,SELT,P&Q's Market,-52.15,52.15,\N,C,N
CHK01,Y,E4,CA,1996-02-21,    ,1289,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E6,CL,1996-02-21,    ,SELT,Fashion World,-74.39,74.39,\N,C,N
CHK01,Y,E4,GA,1996-02-21,    ,SELT,Pump-It Gas,-14.00,14.00,\N,C,N
CHK01,Y,E4,CA,1996-02-24,    ,2067,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,A,IO,1996-02-24,    ,2066,*** Deposit ***,10.00,-10.00,\N,D,N
CHK01,Y,E4,GA,1996-02-26,    ,SELT,Pump-It Gas,-10.11,10.11,\N,C,N
CHK01,Y,E4,FO,1996-02-26,    ,SELT,P&Q's Market,-25.55,25.55,\N,C,N
CHK01,Y,E7,PT,1996-02-27,    ,SELT,Pets for You ,-12.58,12.58,\N,C,N
CHK01,Y,E7,HG,1996-02-27,    ,SELT,Home Builder's Warehouse,-17.04,17.04,\N,C,N
CHK01,Y,E6,CL,1996-02-28,    ,SELT,Lucky You Fashion,-12.49,12.49,\N,C,N
CHK01,Y,E7,HG,1996-02-28,    ,SELT,Things-R-Us,-10.48,10.48,\N,C,N
CHK01,Y,E4,GA,1996-02-28,    ,SELT,Pump-It Gas,-15.00,15.00,\N,C,N
CHK01,Y,A,IS,1996-02-28,    ,PAYR,*** Deposit ***,1385.87,-1385.87,\N,D,N
CHK01,Y,E4,FO,1996-02-28,    ,SELT,Come & Shop,-63.29,63.29,\N,C,N
CHK01,Y,E6,ET,1996-02-28,    ,SELT,Cappucino's,-46.38,46.38,\N,C,N
CC02,Y,X,XX,1996-03-01,3324,    ,--- Payment ---,-12.99,12.99,\N,P,N
CHK01,Y,E1,GH,1996-03-01,3325,    ,Stay-Warm Gas Company,-23.75,23.75,\N,C,N
CHK01,Y,E6,CL,1996-03-01,3324,    ,Just Dresses,-12.99,12.99,\N,C,N
CHK01,Y,E5,ME,1996-03-01,3327,    ,Ronald Sayah M.D.,-45.30,45.30,\N,C,Y
CHK01,Y,E1,MG,1996-03-01,3328,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,PH,1996-03-01,3332,    ,Cellular Phone Carriers,-39.02,39.02,\N,C,N
CHK01,Y,E1,AU,1996-03-01,3333,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E5,DE,1996-03-01,3334,    ,Richard Hurtz D.D.S.,-17.00,17.00,\N,C,Y
CHK01,Y,X,XX,1996-03-01,3329,    ,1st National MasterCard,-101.84,101.84,\N,C,N
CHK01,Y,E1,CONDO,1996-03-01,3330,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,PH,1996-03-01,3331,    ,Reach Out Telephone,-32.35,32.35,\N,C,N
CHK01,Y,E1,EC,1996-03-01,3326,    ,Bright Electric Light Plant,-98.76,98.76,\N,C,N
CHK01,Y,E4,GA,1996-03-02,    ,SELT,Pump-It Gas,-10.92,10.92,\N,C,N
CHK01,Y,E4,FO,1996-03-03,    ,SELT,P&Q's Market,-40.70,40.70,\N,C,N
CHK01,Y,E7,PT,1996-03-03,    ,SELT,Pets for You ,-8.18,8.18,\N,C,N
CHK01,Y,X,XX,1996-03-03,    ,4945,*** Deposit ***,887.40,-887.40,\N,D,N
CHK01,Y,E4,GA,1996-03-05,    ,SELT,Pump-It Gas,-17.71,17.71,\N,C,N
CHK01,Y,E4,CA,1996-03-05,    ,5219,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E7,HG,1996-03-06,    ,SELT,Office Supplies Warehouse,-25.81,25.81,"Lamp, etc.",C,N
CHK01,Y,E8,GF,1996-03-07,    ,SELT,Come & Shop,-32.78,32.78,\N,C,N
CHK01,Y,E8,GF,1996-03-10,    ,SELT,Poor's Department Store,-12.58,12.58,\N,C,N
CHK01,Y,E4,FO,1996-03-10,    ,SELT,P&Q's Market,-32.30,32.30,\N,C,N
CHK01,Y,E4,GA,1996-03-10,    ,SELT,Pump-It Gas,-16.54,16.54,\N,C,N
CHK01,Y,E4,CA,1996-03-11,    ,6856,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,A,II,1996-03-14,    ,    ,*** Interest ***,1.73,-1.73,\N,D,N
CHK01,Y,A,IS,1996-03-15,    ,PAYR,*** Deposit ***,1385.88,-1385.88,\N,D,N
CHK01,Y,A,IO,1996-03-17,    ,8466,*** Deposit ***,705.00,-705.00,\N,D,N
CHK01,Y,E4,FO,1996-03-17,    ,SELT,P&Q's Market,-55.47,55.47,\N,C,N
CC02,Y,E6,CL,1996-03-18,    ,    ,Pajamas,6.99,6.99,\N,C,N
CHK01,Y,E9,HF,1996-03-18,    ,SELT,Discount Warehouse,-60.36,60.36,\N,C,N
CHK01,Y,E7,PT,1996-03-18,    ,SELT,Pets for You ,-25.17,25.17,Fish,C,N
CHK01,Y,E4,GA,1996-03-18,    ,SELT,Pump-It Gas,-16.68,16.68,\N,C,N
CHK01,Y,E4,CA,1996-03-20,    ,162,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,CA,1996-03-23,    ,964,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1996-03-23,    ,SELT,Pump-It Gas,-11.00,11.00,\N,C,N
CHK01,Y,E7,PT,1996-03-24,    ,SELT,Pets for You ,-16.03,16.03,\N,C,N
CHK01,Y,E7,PT,1996-03-24,    ,SELT,Pets for You ,-16.79,16.79,Fish,C,N
CHK01,Y,E4,FO,1996-03-24,    ,SELT,P&Q's Market,-16.01,16.01,\N,C,N
CHK01,Y,E7,BS,1996-03-25,    ,SELT,Office Supplies Warehouse,-15.21,15.21,\N,C,N
CHK01,Y,E4,FO,1996-03-25,    ,SELT,P&Q's Market,-23.18,23.18,\N,C,N
CHK01,Y,E4,GA,1996-03-27,    ,SELT,Pump-It Gas,-10.18,10.18,\N,C,N
CHK01,Y,E4,CA,1996-03-28,    ,2319,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E8,GF,1996-03-29,    ,SELT,The Toy Shop,-18.90,18.90,\N,C,N
CHK01,Y,A,IS,1996-03-30,    ,PAYR,*** Deposit ***,1385.87,-1385.87,\N,D,N
CHK01,Y,E4,GA,1996-03-30,    ,SELT,Pump-It Gas,-10.16,10.16,\N,C,N
CHK01,Y,E1,EC,1996-04-01,3336,    ,Bright Electric Light Plant,-70.39,70.39,\N,C,N
CHK01,Y,X,XX,1996-04-01,3345,    ,1st National MasterCard,-2000.00,2000.00,\N,C,N
CHK01,Y,E1,AU,1996-04-01,3338,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,GH,1996-04-01,3339,    ,Stay-Warm Gas Company,-30.24,30.24,\N,C,N
CHK01,Y,E1,MG,1996-04-01,3340,    ,Pay-Me-First Mortgage Corp.,-804.00,804.00,\N,C,N
CHK01,Y,X,XX,1996-04-01,3341,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E1,PH,1996-04-01,3342,    ,Reach Out Telephone,-35.16,35.16,\N,C,N
CHK01,Y,E1,PH,1996-04-01,3343,    ,Cellular Phone Carriers,-43.31,43.31,\N,C,N
CHK01,Y,E1,CONDO,1996-04-01,3344,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E7,HG,1996-04-01,    ,SELT,Things-R-Us,-35.68,35.68,\N,C,N
CHK01,Y,E1,WS,1996-04-01,3337,    ,Water/Sewer Dept.,-57.14,57.14,\N,C,N
CHK01,Y,E4,FO,1996-04-02,    ,SELT,P&Q's Market,-31.46,31.46,\N,C,N
CHK01,Y,E4,CA,1996-04-04,    ,4309,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1996-04-04,    ,SELT,Pump-It Gas,-17.72,17.72,\N,C,N
CHK01,Y,E8,GF,1996-04-06,    ,SELT,Little Gift Shop,-36.12,36.12,Mom Birthday,C,N
CHK01,Y,E4,CA,1996-04-07,    ,5101,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E7,HG,1996-04-07,    ,SELT,The Greenery Nursery,-24.05,24.05,Marigolds,C,N
CHK01,Y,E4,CA,1996-04-09,    ,5670,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1996-04-09,    ,SELT,Pump-It Gas,-16.00,16.00,\N,C,N
CHK01,Y,E4,FO,1996-04-13,    ,SELT,P&Q's Market,-37.53,37.53,\N,C,N
CHK01,Y,A,II,1996-04-13,    ,    ,*** Interest ***,2.73,-2.73,\N,D,N
CHK01,Y,E6,CL,1996-04-15,    ,SELT,R.T. Brown's,-63.34,63.34,"Jumpsuit, purse, Xmas",C,N
CHK01,Y,E8,GF,1996-04-15,    ,SELT,U-Save-With-Us,-28.30,28.30,\N,C,N
CHK01,Y,A,IS,1996-04-15,    ,PAYR,*** Deposit ***,1385.88,-1385.88,\N,D,N
CHK01,Y,E4,FO,1996-04-15,    ,SELT,Come & Shop,-45.46,45.46,\N,C,N
CHK01,Y,E4,GA,1996-04-15,    ,SELT,Pump-It Gas,-18.45,18.45,\N,C,N
CHK01,Y,E6,CL,1996-04-16,    ,SELT,R.T. Brown's,-9.99,9.99,\N,C,N
CHK01,Y,E4,CA,1996-04-20,    ,8465,--- Withdrawal ---,-20.00,20.00,\N,W,N
CHK01,Y,E4,GA,1996-04-21,    ,SELT,Pump-It Gas,-10.60,10.60,\N,C,N
CHK01,Y,E7,HG,1996-04-22,    ,SELT,Home Builder's Warehouse,-42.45,42.45,\N,C,N
CHK01,Y,E4,FO,1996-04-22,    ,SELT,P&Q's Market,-36.37,36.37,\N,C,N
CHK01,Y,X,XX,1996-04-24,    ,SELT,CompuServe,-36.20,36.20,\N,C,N
CHK01,Y,E4,GA,1996-04-25,    ,SELT,Pump-It Gas,-18.03,18.03,\N,C,N
CHK01,Y,E4,CA,1996-04-26,    ,819,--- Withdrawal ---,-20.00,20.00,\N,W,N
CHK01,Y,E4,FO,1996-04-26,    ,SELT,P&Q's Market,-58.74,58.74,\N,C,N
CHK01,Y,X,XX,1996-04-27,    ,SELT,CompuServe,-49.84,49.84,\N,C,N
CHK01,Y,A,IO,1996-04-29,    ,1916,*** Deposit ***,1100.00,-1100.00,\N,D,N
CHK01,Y,E4,CA,1996-04-29,    ,1917,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E6,PH,1996-04-30,    ,SELT,Office Supplies Warehouse,-31.47,31.47,Phone cord,C,N
CHK01,Y,E7,HG,1996-04-30,    ,SELT,Things-R-Us,-13.94,13.94,Halloween,C,N
CHK01,Y,E4,FO,1996-04-30,    ,SELT,P&Q's Market,-2.66,2.66,\N,C,N
CHK01,Y,A,IS,1996-04-30,    ,PAYR,*** Deposit ***,1385.87,-1385.87,\N,D,N
CC02,Y,X,XX,1996-05-01,3354,    ,--- Payment ---,-6.99,6.99,\N,P,N
CHK01,Y,E6,CL,1996-05-01,    ,SELT,R.T. Brown's,-14.99,14.99,Shoes,C,N
CHK01,Y,E4,GA,1996-05-01,    ,SELT,Pump-It Gas,-18.00,18.00,\N,C,N
CHK01,Y,X,XX,1996-05-01,3346,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E5,ME,1996-05-01,3347,    ,"Arthur Jones, M.D.",-14.00,14.00,\N,C,Y
CHK01,Y,E1,PH,1996-05-01,3348,    ,Reach Out Telephone,-70.11,70.11,\N,C,N
CHK01,Y,E1,GH,1996-05-01,3349,    ,Stay-Warm Gas Company,-36.81,36.81,\N,C,N
CHK01,Y,E1,EC,1996-05-01,3350,    ,Bright Electric Light Plant,-66.51,66.51,\N,C,N
CHK01,Y,E1,PH,1996-05-01,3351,    ,Cellular Phone Carriers,-42.71,42.71,\N,C,N
CHK01,Y,X,XX,1996-05-01,3352,    ,Fashion World,-64.40,64.40,\N,C,N
CHK01,Y,E5,DE,1996-05-01,3353,    ,Richard Hurtz D.D.S.,-79.20,79.20,\N,C,Y
CHK01,Y,X,XX,1996-05-01,3354,    ,Just Dresses,-6.99,6.99,\N,C,N
CHK01,Y,X,XX,1996-05-01,3356,    ,1st National MasterCard,-1253.90,1253.90,\N,C,N
CHK01,Y,E1,MG,1996-05-01,3357,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,CONDO,1996-05-01,3358,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E9,BE,1996-05-01,3359,    ,House of Tom Hair Salon,-8.96,8.96,\N,C,N
CHK01,Y,E4,CA,1996-05-02,    ,2896,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E6,CL,1996-05-03,    ,SELT,Fashion World,-80.00,80.00,Jacket,C,N
CHK01,Y,E4,FO,1995-05-03,    ,SELT,P&Q's Market,-27.10,27.10,\N,C,N
CHK01,Y,E7,AR,1996-05-04,    ,SELT,Ron's Auto,-46.78,46.78,Door Handle,C,N
CHK01,Y,E6,CL,1996-05-04,    ,SELT,ConCannon's,-18.38,18.38,wallet,C,N
CHK01,Y,E7,CO,1996-05-05,    ,SELT,Home Builder's Warehouse,-21.04,21.04,"Paint, etc.",C,N
CHK01,Y,E4,GA,1996-05-06,    ,SELT,Pump-It Gas,-12.02,12.02,\N,C,N
CHK01,Y,X,XX,1996-05-09,    ,SELT,CompuServe,-11.62,11.62,\N,C,N
CHK01,Y,E7,HG,1996-05-09,    ,SELT,Things-R-Us,-17.59,17.59,\N,C,N
CHK01,Y,E4,FO,1996-05-10,    ,SELT,P&Q's Market,-70.83,70.83,\N,C,N
CHK01,Y,E9,BE,1996-05-12,    ,SELT,It's You Hair Salon,-81.45,81.45,\N,C,N
CHK01,Y,E4,GA,1996-05-12,    ,SELT,Pump-It Gas,-18.95,18.95,\N,C,N
CHK01,Y,E4,CA,1996-05-13,    ,5668,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,X,XX,1996-05-13,    ,5671,--- Transfer ---,300.00,-300.00,\N,D,N
CHK01,Y,E1,AU,1996-05-13,3355,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E3,BC,1996-05-14,    ,SELT,Bank Service Fee,-1.00,1.00,\N,C,N
CHK01,Y,A,II,1996-05-14,    ,    ,*** Interest ***,1.50,-1.50,\N,D,N
CHK01,Y,A,IS,1996-05-15,    ,PAYR,*** Deposit ***,1385.88,-1385.88,\N,D,N
CHK01,Y,E4,GA,1996-05-16,    ,SELT,Pump-It Gas,-13.35,13.35,\N,C,N
CHK01,Y,E3,BC,1996-05-17,    ,SELT,ATM Mini-Statement,-1.50,1.50,\N,W,N
CHK01,Y,E7,PT,1996-05-19,    ,SELT,Pets for You ,-25.45,25.45,Pet food,C,N
CHK01,Y,E4,FO,1996-05-19,    ,SELT,P&Q's Market,-49.30,49.30,\N,C,N
CHK01,Y,E4,GA,1996-05-22,    ,SELT,Pump-It Gas,-18.01,18.01,\N,C,N
CHK01,Y,E4,FO,1996-05-22,    ,SELT,P&Q's Market,-18.43,18.43,\N,C,N
CHK01,Y,E7,HG,1996-05-25,    ,SELT,Home Builder's Warehouse,-10.31,10.31,Xmas Lights,C,N
CHK01,Y,E7,HG,1996-05-25,    ,SELT,Fred's Dept. Store,-13.54,13.54,\N,C,N
CHK01,Y,E6,CL,1996-05-26,    ,SELT,R.T. Brown's,-19.99,19.99,\N,C,N
CHK01,Y,E8,GF,1996-05-26,    ,SELT,Bath Merchants,-36.74,36.74,Blanket,C,N
CHK01,Y,E4,CA,1996-05-26,    ,8583,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1996-05-26,    ,8583,P&Q's Market,-76.31,76.31,\N,C,N
CHK01,Y,E3,BC,1996-05-28,    ,8546,Bank Service Fee,-1.50,1.50,\N,W,N
CHK01,Y,E4,CA,1996-05-28,    ,8546,--- Withdrawal ---,-50.00,50.00,\N,W,N
CHK01,Y,A,IS,1996-05-30,    ,PAYR,*** Deposit ***,1385.87,-1385.87,\N,D,N
CHK01,Y,E4,GA,1996-05-30,    ,SELT,Pump-It Gas,-10.12,10.12,\N,C,N
CHK01,Y,X,XX,1996-06-01,    ,SELT,CompuServe,-11.57,11.57,\N,C,N
CHK01,Y,X,XX,1996-06-01,3360,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E1,HI,1996-06-01,3361,    ,Fender-Bender Home Insurance,-170.00,170.00,\N,C,N
CHK01,Y,E1,EC,1996-06-01,3362,    ,Bright Electric Light Plant,-39.28,39.28,\N,C,N
CHK01,Y,X,XX,1996-06-01,3363,    ,Major Department Store,-228.45,228.45,\N,C,N
CHK01,Y,X,XX,1996-06-01,3364,    ,Discover,-72.37,72.37,\N,C,N
CHK01,Y,X,XX,1996-06-01,3365,    ,1st National MasterCard,-107.55,107.55,\N,C,N
CHK01,Y,E1,AU,1996-06-01,3366,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,GH,1996-06-01,3367,    ,Stay-Warm Gas Company,-56.90,56.90,\N,C,N
CHK01,Y,E1,CONDO,1996-06-01,3368,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1996-06-01,3369,    ,Pay-Me-First Mortgage Corp.,-804.00,804.00,\N,C,N
CHK01,Y,E1,PH,1996-06-01,3370,    ,Reach Out Telephone,-64.29,64.29,\N,C,N
CHK01,Y,E1,PH,1996-06-01,3371,    ,Cellular Phone Carriers,-44.27,44.27,\N,C,N
CHK01,Y,E4,GA,1996-06-02,    ,SELT,Pump-It Gas,-18.00,18.00,\N,C,N
CHK01,Y,E3,BC,1996-06-04,    ,8987,Bank Service Fee,-1.50,1.50,\N,W,N
CHK01,Y,E4,CA,1996-06-04,    ,8987,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E1,PH,1996-06-05,3372,    ,Cellular Phone Carriers,-7.94,7.94,\N,C,N
CHK01,Y,A,IO,1996-06-06,    ,3829,*** Deposit ***,340.00,-340.00,\N,D,N
CHK01,Y,E1,WS,1996-06-06,3373,    ,Water/Sewer Dept.,-45.96,45.96,\N,C,N
CHK01,Y,E4,FO,1996-06-08,    ,SELT,P&Q's Market,-81.80,81.80,\N,C,N
CHK01,Y,E4,FO,1996-06-10,    ,SELT,P&Q's Market,-70.84,70.84,\N,C,N
CHK01,Y,X,XX,1996-06-11,    ,3543,*** Deposit ***,219.50,-219.50,\N,D,N
CHK01,Y,E4,GA,1996-06-11,    ,SELT,Pump-It Gas,-17.05,17.05,\N,C,N
CHK01,Y,E8,GF,1996-06-11,3374,    ,Better Homes & Gardens,-8.50,8.50,\N,C,N
CHK01,Y,E6,CL,1996-06-11,    ,SELT,R.T. Brown's,19.99,-19.99,\N,C,N
CHK01,Y,A,II,1996-06-13,    ,    ,*** Interest ***,1.14,-1.14,\N,D,N
CHK01,Y,E3,BC,1996-06-14,    ,4761,Bank Service Fee,-1.50,1.50,\N,W,N
CHK01,Y,E4,CA,1996-06-14,    ,4761,--- Withdrawal ---,-50.00,50.00,\N,W,N
CHK01,Y,A,IS,1996-06-15,    ,PAYR,*** Deposit ***,1385.88,-1385.88,\N,D,N
CHK01,Y,E4,GA,1996-06-16,    ,SELT,Pump-It Gas,-10.05,10.05,\N,C,N
CHK01,Y,E4,FO,1996-06-17,    ,SELT,P&Q's Market,-63.18,63.18,\N,C,N
CHK01,Y,E6,CL,1996-06-18,    ,SELT,Major Department Store,-44.60,44.60,\N,C,N
CHK01,Y,E8,GF,1996-06-18,    ,SELT,Things-R-Us,-15.18,15.18,\N,C,N
CHK01,Y,E6,CL,1996-06-18,    ,SELT,Major Department Store,25.73,-25.73,\N,C,N
CHK01,Y,E8,GF,1996-06-18,    ,SELT,D.W.T.,-11.82,11.82,Xmas Gifts,C,N
CHK01,Y,E4,CA,1996-06-18,    ,5521,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E6,CL,1996-06-18,    ,SELT,Major Department Store,-15.43,15.43,\N,C,N
CHK01,Y,E9,BE,1996-06-18,    ,SELT,It's You Hair Salon,-17.50,17.50,\N,C,N
CHK01,Y,E4,GA,1996-06-18,    ,SELT,Pump-It Gas,-13.00,13.00,\N,C,N
CHK01,Y,E8,GF,1996-06-21,    ,SELT,Come & Shop,-49.56,49.56,\N,C,N
CHK01,Y,E7,PT,1996-06-22,    ,SELT,Bow-Wow Animal Hospital,-53.00,53.00,\N,C,N
CHK01,Y,X,XX,1996-06-22,    ,6777,--- Transfer ---,1000.00,-1000.00,\N,D,N
CHK01,Y,E4,FO,1996-06-22,    ,SELT,Come & Shop,-84.31,84.31,\N,C,N
CHK01,Y,E8,GF,1996-06-23,    ,SELT,P&Q's Market,-57.69,57.69,\N,C,N
CHK01,Y,E4,GA,1996-06-23,    ,SELT,Pump-It Gas,-17.79,17.79,\N,C,N
CHK01,Y,E7,BS,1996-06-26,    ,SELT,Office Supplies Warehouse,-421.51,421.51,\N,C,N
CHK01,Y,E7,BS,1996-06-27,    ,SELT,Office Supplies Warehouse,31.49,-31.49,\N,C,N
CHK01,Y,E4,FO,1996-06-29,    ,SELT,P&Q's Market,-46.89,46.89,\N,C,N
CHK01,Y,E4,CA,1996-06-30,    ,8780,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,A,IS,1996-06-30,    ,PAYR,*** Deposit ***,1385.87,-1385.87,\N,D,N
CHK01,Y,E4,CA,1996-06-30,    ,SELT,P&Q's Market,-57.69,57.69,\N,C,N
CHK01,Y,E8,GF,1996-07-02,    ,SELT,Bath Merchants,36.74,-36.74,\N,C,N
CHK01,Y,E7,HG,1996-07-02,    ,SELT,Home Builder's Warehouse,-18.99,18.99,\N,C,N
CHK01,Y,E7,BS,1996-07-02,    ,SELT,Office Supplies Warehouse,10.50,-10.50,\N,C,N
CHK01,Y,X,XX,1996-07-06,    ,SELT,CompuServe,-16.11,16.11,\N,C,N
CHK01,Y,E4,CA,1996-07-06,    ,1404,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1996-07-07,    ,SELT,Pump-It Gas,-16.92,16.92,\N,C,N
CHK01,Y,X,XX,1996-07-07,3375,    ,Major Department Store,-129.99,129.99,\N,C,N
CHK01,Y,E1,GH,1996-07-07,3376,    ,Stay-Warm Gas Company,-115.60,115.60,\N,C,N
CHK01,Y,E1,EC,1996-07-07,3378,    ,Bright Electric Light Plant,-56.43,56.43,\N,C,N
CHK01,Y,E1,CONDO,1996-07-07,3379,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1996-07-07,3380,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,PH,1996-07-07,3383,    ,Reach Out Telephone,-67.95,67.95,\N,C,N
CHK01,Y,E1,PH,1996-07-07,3384,    ,Cellular Phone Carriers,-24.71,24.71,\N,C,N
CHK01,Y,E7,PT,1996-07-07,    ,SELT,Pets for You ,-48.65,48.65,Cat Toys,C,N
CHK01,Y,A,IS,1996-07-15,    ,PAYR,*** Deposit ***,1395.32,-1395.32,\N,D,N
CHK01,Y,E7,CO,1996-07-08,    ,SELT,Home Builder's Warehouse,-19.90,19.90,Knobs,C,N
CHK01,Y,E4,FO,1996-07-08,    ,SELT,P&Q's Market,-29.60,29.60,\N,C,N
CHK01,Y,E4,CA,1996-07-09,    ,2413,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,X,XX,1996-07-10,3381,    ,1st National MasterCard,-67.09,67.09,\N,C,N
CHK01,Y,X,XX,1996-07-12,3382,    ,Discover,-520.42,520.42,\N,C,N
CHK01,Y,E6,ET,1996-07-13,    ,SELT,The Cactus Club,-20.70,20.70,\N,C,N
CHK01,Y,A,II,1996-07-13,    ,    ,*** Interest ***,2.31,-2.31,\N,D,N
CHK01,Y,E1,AU,1996-07-13,3377,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E7,CO,1996-07-14,    ,SELT,Home Builder's Warehouse,-33.76,33.76,\N,C,N
CHK01,Y,E7,HG,1996-07-14,    ,SELT,Home Builder's Warehouse,15.95,-15.95,\N,C,N
CHK01,Y,E6,CL,1996-07-14,    ,SELT,R.T. Brown's,-26.00,26.00,\N,C,N
CHK01,Y,X,XX,1996-07-15,3385,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E4,GA,1996-07-15,    ,SELT,Pump-It Gas,-17.81,17.81,\N,C,N
CHK01,Y,E4,CA,1996-07-15,    ,3902,--- Withdrawal ---,-80.00,80.00,\N,W,N
CHK01,Y,E1,AI,1996-07-15,    ,AUTO,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,E1,AI,1996-07-16,    ,3947,Insurance Overpayment Refund,41.54,-41.54,\N,D,N
CHK01,Y,E5,ME,1996-07-16,3387,    ,Ronald Sayah M.D.,-22.70,22.70,\N,C,Y
CHK01,Y,E4,GA,1996-07-17,    ,SELT,Pump-It Gas,-18.00,18.00,\N,C,N
CHK01,Y,E7,HG,1996-07-20,    ,SELT,Home Builder's Warehouse,-32.11,32.11,\N,C,N
CHK01,Y,E4,FO,1996-07-20,    ,SELT,P&Q's Market,-53.09,53.09,\N,C,N
CHK01,Y,E4,CA,1996-07-20,    ,5007,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1996-07-20,    ,SELT,Pump-It Gas,-12.00,12.00,\N,C,N
CHK01,Y,E6,CL,1996-07-22,    ,SELT,Just Dresses,-34.98,34.98,\N,C,N
CHK01,Y,E4,CA,1996-07-23,    ,6001,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E5,ME,1996-07-23,3388,    ,Blood Analysis Labs,-51.25,51.25,\N,C,Y
CHK01,Y,E4,GA,1996-07-24,    ,SELT,Pump-It Gas,-14.71,14.71,\N,C,N
CHK01,Y,E7,CO,1996-07-25,3389,    ,Living Colors Painters,-180.00,180.00,Painting,C,N
CHK01,Y,E4,CA,1996-07-27,    ,5596,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,FO,1996-07-27,    ,SELT,P&Q's Market,-53.75,53.75,\N,C,N
CHK01,Y,E7,HG,1996-07-27,3390,    ,Sandpiper Sales,-11.54,11.54,\N,C,N
CHK01,Y,E6,ET,1996-07-28,    ,SELT,La Cantina Restaurant,-26.21,26.21,\N,C,N
CHK01,Y,E4,GA,1996-07-28,    ,SELT,Pump-It Gas,-17.81,17.81,\N,C,N
CHK01,Y,E4,CA,1996-07-28,    ,7170,--- Withdrawal ---,-80.00,80.00,\N,W,N
CHK01,Y,E8,GF,1996-07-28,    ,SELT,Discount Warehouse,83.99,-83.99,\N,C,N
CHK01,Y,E6,CL,1996-07-29,    ,SELT,Armando's,-14.99,14.99,\N,C,N
CHK01,Y,E7,BS,1996-07-31,    ,SELT,Office Supplies Warehouse,-14.32,14.32,\N,C,N
CHK01,Y,A,IS,1996-07-31,    ,PAYR,*** Deposit ***,1395.30,-1395.30,\N,D,N
CHK01,Y,E4,FO,1996-08-01,    ,SELT,P&Q's Market,-9.62,9.62,\N,C,N
CHK01,Y,E1,MG,1996-08-01,3391,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,CONDO,1996-08-01,3392,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,EC,1996-08-01,3393,    ,Bright Electric Light Plant,-67.05,67.05,\N,C,N
CHK01,Y,X,XX,1996-08-01,3395,    ,1st National MasterCard,-39.00,39.00,\N,C,N
CHK01,Y,E1,PH,1996-08-01,3396,    ,Reach Out Telephone,-30.27,30.27,\N,C,N
CHK01,Y,E1,PH,1996-08-01,3397,    ,Cellular Phone Carriers,-52.97,52.97,\N,C,N
CHK01,Y,E1,AU,1996-08-01,3398,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,GH,1996-08-01,3394,    ,Stay-Warm Gas Company,-126.77,126.77,\N,C,N
CHK01,Y,E4,GA,1996-08-02,    ,SELT,Pump-It Gas,-12.00,12.00,\N,C,N
CHK01,Y,X,XX,1996-08-03,    ,SELT,CompuServe,-17.69,17.69,\N,C,N
CHK01,Y,E4,FO,1996-08-03,    ,SELT,P&Q's Market,-48.15,48.15,\N,C,N
CHK01,Y,E6,ET,1996-08-05,    ,SELT,Office Supplies Warehouse,-39.87,39.87,Software,C,N
CHK01,Y,E4,CA,1996-08-07,    ,873,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E1,AI,1996-08-07,    ,877,Insurance Overpayment Refund,52.80,-52.80,\N,D,N
CHK01,Y,E4,FO,1996-08-09,    ,SELT,Come & Shop,-78.86,78.86,\N,C,N
CHK01,Y,E4,CA,1996-08-10,    ,1708,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1996-08-11,    ,SELT,Pump-It Gas,-17.00,17.00,\N,C,N
CHK01,Y,A,IO,1996-08-11,    ,1857,*** Deposit ***,25.00,-25.00,\N,D,N
CHK01,Y,A,II,1996-08-13,    ,    ,*** Interest ***,1.46,-1.46,\N,D,N
CHK01,Y,E4,FO,1996-08-15,    ,SELT,P&Q's Market,-32.13,32.13,\N,C,N
CHK01,Y,E1,AI,1996-08-15,    ,AUTO,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,A,IS,1996-08-15,    ,PAYR,*** Deposit ***,1395.32,-1395.32,\N,D,N
CHK01,Y,E4,GA,1996-08-17,    ,SELT,Pump-It Gas,-18.41,18.41,\N,C,N
CHK01,Y,E4,CA,1996-08-17,    ,6106,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E7,AR,1996-08-18,    ,SELT,Lubes-R-Us,-33.13,33.13,\N,C,N
CHK01,Y,E4,FO,1996-08-18,    ,SELT,P&Q's Market,-87.06,87.06,\N,C,N
CHK01,Y,X,XX,1996-08-18,    ,6436,*** Deposit ***,8.55,-8.55,\N,D,N
CHK01,Y,E6,ET,1996-08-19,    ,SELT,Muzak For You,-38.81,38.81,CDs,C,N
CHK01,Y,E6,CL,1996-08-20,    ,SELT,R.T. Brown's,-16.28,16.28,\N,C,N
CHK01,Y,E4,CA,1996-08-21,    ,4548,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,A,II,1996-08-21,    ,    ,*** Interest ***,0.39,-0.39,\N,D,N
CHK01,Y,E4,GA,1996-08-23,    ,SELT,Pump-It Gas,-14.92,14.92,\N,C,N
CHK01,Y,E4,CA,1996-08-23,    ,5255,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,FO,1996-08-25,    ,SELT,P&Q's Market,-35.34,35.34,\N,C,N
CHK01,Y,E4,GA,1996-08-26,    ,SELT,Pump-It Gas,-11.79,11.79,\N,C,N
CHK01,Y,E7,HG,1996-08-26,    ,SELT,Kingston's,-25.18,25.18,\N,C,N
CHK01,Y,E4,CA,1996-08-27,    ,6365,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,A,IS,1996-08-28,    ,PAYR,*** Deposit ***,1395.30,-1395.30,\N,D,N
CHK01,Y,X,XX,1996-09-01,3400,    ,Major Department Store,-89.23,89.23,\N,C,N
CHK01,Y,E1,EC,1996-09-01,3402,    ,Bright Electric Light Plant,-54.95,54.95,\N,C,N
CHK01,Y,E1,GH,1996-09-01,3403,    ,Stay-Warm Gas Company,-139.22,139.22,\N,C,N
CHK01,Y,X,XX,1996-09-01,3404,    ,1st National MasterCard,-17.00,17.00,\N,C,N
CHK01,Y,E1,MG,1996-09-01,3405,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,X,XX,1996-09-01,3406,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,E1,CONDO,1996-09-01,3407,    ,Home Sweet Home Condo Trust,-31.00,31.00,\N,C,N
CHK01,Y,E3,AF,1996-09-01,3401,    ,MyTown - Excise,-102.50,102.50,Excise 1995,C,N
CHK01,Y,E4,GA,1996-09-03,    ,SELT,Pump-It Gas,-12.00,12.00,\N,C,N
CHK01,Y,X,XX,1996-09-03,    ,SELT,CompuServe,-15.81,15.81,\N,C,N
CHK01,Y,E4,CA,1996-09-03,    ,7209,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E7,PT,1996-09-04,    ,SELT,Pets for You ,-8.25,8.25,\N,C,N
CHK01,Y,E4,FO,1996-09-04,    ,SELT,P&Q's Market,-42.29,42.29,\N,C,N
CHK01,Y,E4,CA,1996-09-04,    ,7596,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E1,PH,1996-09-06,3411,    ,Reach Out Telephone,-32.64,32.64,\N,C,N
CHK01,Y,E1,PH,1996-09-06,3412,    ,Cellular Phone Carriers,-36.30,36.30,\N,C,N
CHK01,Y,E1,WS,1996-09-06,3413,    ,Water/Sewer Dept.,-53.70,53.70,\N,C,N
CHK01,Y,E4,GA,1996-09-07,    ,SELT,Pump-It Gas,-13.91,13.91,\N,C,N
CHK01,Y,E4,FO,1996-09-07,    ,SELT,P&Q's Market,-38.59,38.59,\N,C,N
CHK01,Y,E4,GA,1996-09-10,    ,SELT,Pump-It Gas,-11.91,11.91,\N,C,N
CC02,Y,E6,CL,1996-09-11,    ,    ,Dresses,76.50,76.50,\N,C,N
CHK01,Y,E4,CA,1996-09-11,    ,474,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1996-09-11,    ,SELT,Come & Shop,-64.86,64.86,\N,C,N
CHK01,Y,E7,HG,1996-09-12,    ,SELT,The Greenery Nursery,-8.38,8.38,Office Plant,C,N
CHK01,Y,E7,BS,1996-09-13,    ,SELT,Office Supplies Warehouse,-19.41,19.41,Paper,C,N
CHK01,Y,E1,AU,1996-09-13,3409,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E4,GA,1996-09-14,    ,SELT,Pump-It Gas,-17.13,17.13,\N,C,N
CHK01,Y,E4,CA,1996-09-14,    ,1214,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,A,II,1996-09-14,    ,    ,*** Interest ***,1.16,-1.16,\N,D,N
CHK01,Y,E1,AI,1996-09-15,    ,AUTO,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,A,IS,1996-09-15,    ,PAYR,*** Deposit ***,1395.32,-1395.32,\N,D,N
CHK01,Y,X,XX,1996-09-15,3410,    ,Discover,-608.94,608.94,\N,C,N
CHK01,Y,E7,HG,1996-09-18,    ,SELT,Things-R-Us,-10.68,10.68,\N,C,N
CHK01,Y,X,XX,1996-09-18,    ,2384,*** Deposit ***,8.50,-8.50,\N,D,N
CHK01,Y,E4,FO,1996-09-19,    ,SELT,P&Q's Market,-58.61,58.61,\N,C,N
CHK01,Y,E4,GA,1996-09-20,    ,SELT,Pump-It Gas,-11.79,11.79,\N,C,N
CHK01,Y,E4,CA,1996-09-21,    ,3110,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,X,XX,1996-09-22,    ,SELT,CompuServe,-8.39,8.39,\N,C,N
CHK01,Y,E4,CA,1996-09-24,    ,3970,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1996-09-24,    ,SELT,P&Q's Market,-57.84,57.84,\N,C,N
CHK01,Y,E8,GF,1996-09-25,    ,SELT,Little Prof. Book Center,-22.04,22.04,\N,C,N
CHK01,Y,E6,CL,1996-09-25,    ,SELT,Lucky You Fashion,-23.98,23.98,Stretch Pants /T-Shirt,C,N
CHK01,Y,E8,GF,1996-09-26,    ,SELT,Discount Warehouse,-45.69,45.69,\N,C,N
CHK01,Y,E6,CL,1996-09-26,    ,SELT,R.T. Brown's,-29.99,29.99,Dress,C,N
CHK01,Y,E4,GA,1996-09-27,    ,SELT,Pump-It Gas,-11.82,11.82,\N,C,N
CHK01,Y,A,II,1996-09-27,    ,    ,*** Interest ***,0.54,-0.54,\N,D,N
CHK01,Y,E4,CA,1996-09-28,    ,5213,--- Withdrawal ---,-60.00,60.00,\N,C,N
CHK01,Y,E3,BC,1996-09-28,    ,    ,Bank Monthly Fee,-1.00,1.00,\N,C,N
CHK01,Y,E4,GA,1996-09-29,    ,SELT,Pump-It Gas,-7.00,7.00,\N,C,N
CHK01,Y,A,IS,1996-09-30,    ,PAYR,*** Deposit ***,1395.30,-1395.30,\N,D,N
CHK01,Y,E6,CL,1996-10-01,    ,SELT,Armando's,-19.98,19.98,\N,C,N
CHK01,Y,X,XX,1996-10-01,3422,    ,Discover,-78.15,78.15,Payment,C,N
CHK01,Y,X,XX,1996-10-01,    ,6263,*** Deposit ***,45.37,-45.37,\N,D,N
CHK01,Y,E4,CA,1996-10-01,    ,6264,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E1,PH,1996-10-01,3418,    ,Reach Out Telephone,-40.39,40.39,\N,C,N
CHK01,Y,E1,GH,1996-10-01,3419,    ,Stay-Warm Gas Company,-123.85,123.85,\N,C,N
CHK01,Y,E8,CH,1996-10-01,3420,    ,Magazine Marketing,-39.95,39.95,\N,C,Y
CHK01,Y,E1,EC,1996-10-01,3421,    ,Bright Electric Light Plant,-64.41,64.41,\N,C,N
CHK01,Y,X,XX,1996-10-01,3423,    ,Major Department Store,-65.10,65.10,\N,C,N
CHK01,Y,E1,CONDO,1996-10-01,3424,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1996-10-01,3425,    ,Pay-Me-First Mortgage Corp.,-804.00,804.00,\N,C,N
CHK01,Y,E1,PH,1996-10-01,3426,    ,Cellular Phone Carriers,-30.49,30.49,\N,C,N
CHK01,Y,E6,ET,1996-10-02,    ,SELT,Little Prof. Book Center,-21.41,21.41,\N,C,N
CHK01,Y,E4,GA,1996-10-02,    ,SELT,Pump-It Gas,-17.32,17.32,\N,C,N
CHK01,Y,X,XX,1996-10-03,    ,SELT,CompuServe,-14.12,14.12,\N,C,N
CHK01,Y,E3,BC,1996-10-05,    ,1121,Bank Service Fee,-1.50,1.50,\N,W,N
CHK01,Y,E4,CA,1996-10-05,    ,1121,--- Withdrawal ---,-50.00,50.00,\N,W,N
CHK01,Y,E9,BE,1996-10-08,    ,SELT,It's You Hair Salon,-14.50,14.50,\N,C,N
CHK01,Y,E4,CA,1996-10-08,    ,8222,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,FO,1996-10-08,    ,SELT,P&Q's Market,-38.98,38.98,\N,C,N
CHK01,Y,E4,GA,1996-10-10,    ,SELT,Pump-It Gas,-11.68,11.68,\N,C,N
CHK01,Y,X,XX,1996-10-11,    ,    ,CompuServe,-10.66,10.66,\N,C,N
CHK01,Y,E4,CA,1996-10-12,    ,211,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E1,AU,1996-10-13,3417,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,X,XX,1996-10-13,    ,702,--- Transfer ---,3000.00,-3000.00,\N,D,N
CHK01,Y,E4,GA,1996-10-13,    ,SELT,Pump-It Gas,-11.65,11.65,\N,C,N
CHK01,Y,E4,FO,1996-10-14,    ,SELT,P&Q's Market,-22.81,22.81,\N,C,N
CHK01,Y,E1,AI,1996-10-15,    ,AUTO,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,A,IS,1996-10-15,    ,PAYR,*** Deposit ***,1395.32,-1395.32,\N,D,N
CHK01,Y,E7,CO,1996-10-16,    ,SELT,Home Builder's Warehouse,-25.85,25.85,"Paint, Stain",C,N
CHK01,Y,E3,STAX,1996-10-16,3415,    ,Dept. of Revenue,-543.00,543.00,State Taxes,C,N
CHK01,Y,E4,FO,1996-10-16,    ,SELT,Come & Shop,-9.46,9.46,\N,C,N
CHK01,Y,E3,FTAX,1996-10-16,3414,    ,Internal Revenue Service,-2396.00,2396.00,Federal Taxes,C,N
CHK01,Y,E4,CA,1996-10-17,    ,1664,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1996-10-17,    ,SELT,Pump-It Gas,-17.99,17.99,\N,C,N
CHK01,Y,E4,FO,1996-10-17,    ,SELT,P&Q's Market,-41.65,41.65,\N,C,N
CHK01,Y,X,XX,1996-10-18,    ,    ,CompuServe,-35.11,35.11,\N,C,N
CHK01,Y,E4,GA,1996-10-21,    ,SELT,Pump-It Gas,-16.73,16.73,\N,C,N
CHK01,Y,E7,HG,1996-10-22,    ,SELT,Home Builder's Warehouse,-15.54,15.54,Pansies,C,N
CHK01,Y,E4,CA,1996-10-22,    ,3113,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,FO,1996-10-23,    ,SELT,P&Q's Market,-30.50,30.50,\N,C,N
CHK01,Y,E7,HG,1996-10-23,    ,SELT,The Greenery Nursery,-18.82,18.82,\N,C,N
CHK01,Y,E4,CA,1996-10-25,    ,3827,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,A,II,1996-10-25,    ,    ,*** Interest ***,1.80,-1.80,\N,D,N
CHK01,Y,E4,GA,1996-10-26,    ,SELT,Pump-It Gas,-17.86,17.86,\N,C,N
CHK01,Y,X,XX,1996-10-26,    ,SELT,CompuServe,-24.78,24.78,\N,C,N
CHK01,Y,X,XX,1996-10-26,    ,4304,*** Deposit ***,2300.02,-2300.02,\N,D,N
CHK01,Y,E4,CA,1996-10-26,    ,4305,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E3,BC,1996-10-26,    ,    ,Service Fee,-1.00,1.00,\N,C,N
CHK01,Y,E4,FO,1996-10-27,    ,SELT,Come & Shop,-52.90,52.90,\N,C,N
CHK01,Y,E7,CO,1996-10-29,    ,SELT,Michael's Crafts,-47.83,47.83,Plants,C,N
CHK01,Y,E7,CO,1996-10-29,    ,SELT,Vacuum Repairs,-186.80,186.80,Repairs,C,N
CHK01,Y,E4,CA,1996-10-29,    ,5190,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1996-10-30,    ,SELT,Pump-It Gas,-15.01,15.01,\N,C,N
CHK01,Y,A,IS,1996-10-30,    ,PAYR,*** Deposit ***,1395.30,-1395.30,\N,D,N
CC02,Y,X,XX,1996-11-01,3436,    ,--- Payment ---,-76.50,76.50,\N,P,N
CHK01,Y,E1,MG,1996-11-01,3428,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,CONDO,1996-11-01,3429,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E5,ME,1996-11-01,3431,    ,Fix-em-up Medical Center,-89.20,89.20,\N,C,Y
CHK01,Y,E1,EC,1996-11-01,3433,    ,Bright Electric Light Plant,-60.39,60.39,\N,C,N
CHK01,Y,E1,PH,1996-11-01,3434,    ,Reach Out Telephone,-30.27,30.27,\N,C,N
CHK01,Y,E1,GH,1996-11-01,3435,    ,Stay-Warm Gas Company,-90.16,90.16,\N,C,N
CHK01,Y,E1,PH,1996-11-01,3438,    ,Cellular Phone Carriers,-55.41,55.41,\N,C,N
CHK01,Y,E7,BS,1996-11-01,3437,    ,Check It Out,-7.95,7.95,Checks,C,N
CHK01,Y,E4,GA,1996-11-03,    ,SELT,Pump-It Gas,-11.65,11.65,\N,C,N
CHK01,Y,E4,CA,1996-11-03,    ,6250,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,X,XX,1996-11-05,    ,SELT,CompuServe,-43.12,43.12,\N,C,N
CC02,Y,E6,CL,1996-11-06,    ,    ,Dresses,19.99,19.99,\N,C,N
CHK01,Y,E4,FO,1996-11-07,    ,SELT,P&Q's Market,-17.46,17.46,\N,C,N
CHK01,Y,E4,CA,1996-11-07,    ,7307,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,FO,1996-11-09,    ,SELT,P&Q's Market,-17.97,17.97,\N,C,N
CHK01,Y,E4,GA,1996-11-09,    ,SELT,Pump-It Gas,-11.35,11.35,\N,C,N
CHK01,Y,E4,GA,1996-11-12,    ,SELT,Pump-It Gas,-11.89,11.89,\N,C,N
CHK01,Y,E8,GF,1996-11-13,    ,SELT,D.W.T.,-16.96,16.96,\N,C,N
CHK01,Y,E4,CA,1996-11-13,    ,8965,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E1,AU,1996-11-13,3430,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,X,XX,1996-11-13,3432,    ,Discover,-2273.75,2273.75,\N,C,N
CHK01,Y,X,XX,1996-11-13,3436,    ,Just Dresses,-76.50,76.50,\N,C,N
CHK01,Y,E4,FO,1996-11-14,    ,SELT,P&Q's Market,-52.34,52.34,\N,C,N
CHK01,Y,E8,GF,1996-11-15,    ,SELT,The Greenery Nursery,-33.45,33.45,\N,C,N
CHK01,Y,E1,AI,1996-11-15,    ,AUTO,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,A,IS,1996-11-15,    ,PAYR,*** Deposit ***,1395.32,-1395.32,\N,D,N
CHK01,Y,E5,ME,1996-11-15,    ,SELT,Brown's Pharmacy,-9.33,9.33,\N,C,Y
CHK01,Y,E4,CA,1996-11-16,    ,706,--- Withdrawal ---,-100.00,100.00,\N,W,N
CHK01,Y,E4,FO,1996-11-17,    ,SELT,P&Q's Market,-24.45,24.45,\N,C,N
CHK01,Y,E4,GA,1996-11-17,    ,SELT,Pump-It Gas,-17.37,17.37,\N,C,N
CHK01,Y,X,XX,1996-11-17,    ,1155,*** Deposit ***,527.70,-527.70,\N,D,N
CHK01,Y,E4,FO,1996-11-21,    ,SELT,P&Q's Market,-57.54,57.54,\N,C,N
CHK01,Y,E4,GA,1996-11-24,    ,SELT,Pump-It Gas,-13.10,13.10,\N,C,N
CHK01,Y,X,XX,1996-11-24,    ,3016,*** Deposit ***,59.89,-59.89,\N,D,N
CHK01,Y,A,II,1996-11-26,    ,    ,*** Interest ***,2.72,-2.72,\N,D,N
CHK01,Y,E4,FO,1996-11-27,    ,SELT,P&Q's Market,-77.71,77.71,\N,C,N
CHK01,Y,E4,GA,1996-11-30,    ,SELT,Pump-It Gas,-16.47,16.47,\N,C,N
CHK01,Y,E4,CA,1996-11-30,    ,4667,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E3,BC,1996-11-30,    ,    ,Bank Service Fee,-1.00,1.00,\N,W,N
CHK01,Y,A,IS,1996-11-30,    ,PAYR,*** Deposit ***,1603.90,-1603.90,\N,D,N
CC02,Y,X,XX,1996-12-01,3445,    ,--- Payment ---,-19.99,19.99,\N,P,N
CHK01,Y,X,XX,1996-12-01,3439,    ,Fashion World,-89.47,89.47,\N,C,N
CHK01,Y,E1,EC,1996-12-01,3440,    ,Bright Electric Light Plant,-56.61,56.61,\N,C,N
CHK01,Y,E5,ME,1996-12-01,3441,    ,Fix-em-up Medical Center,-13.60,13.60,\N,C,Y
CHK01,Y,X,XX,1996-12-01,3442,    ,Discover,-432.60,432.60,\N,C,N
CHK01,Y,E1,MG,1996-12-01,3443,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,CONDO,1996-12-01,3444,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,X,XX,1996-12-01,3445,    ,Just Dresses,-19.99,19.99,\N,C,N
CHK01,Y,E1,GH,1996-12-01,3446,    ,Stay-Warm Gas Company,-46.12,46.12,\N,C,N
CHK01,Y,E1,PH,1996-12-01,3447,    ,Reach Out Telephone,-30.27,30.27,\N,C,N
CHK01,Y,X,XX,1996-12-01,3448,    ,1st National MasterCard,-398.50,398.50,\N,C,N
CHK01,Y,E1,AU,1996-12-01,3449,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E1,PH,1996-12-01,3450,    ,Cellular Phone Carriers,-27.86,27.86,\N,C,N
CHK01,Y,X,XX,1996-12-01,3451,    ,AAA Taxi,-8.00,8.00,\N,C,N
CHK01,Y,E4,GA,1996-12-03,    ,SELT,Pump-It Gas,-13.90,13.90,\N,C,N
CHK01,Y,E4,CA,1996-12-03,    ,5847,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,X,XX,1996-12-04,    ,SELT,AAA Taxi,-19.00,19.00,\N,C,N
CHK01,Y,X,XX,1996-12-05,    ,SELT,CompuServe,-14.96,14.96,\N,C,N
CHK01,Y,X,XX,1996-12-08,    ,SELT,Comfy Inns,-188.07,188.07,\N,C,N
CHK01,Y,X,XX,1996-12-08,    ,SELT,CompuServe,-19.71,19.71,\N,C,N
CHK01,Y,E6,ET,1996-12-09,    ,SELT,Musak & You,-16.79,16.79,\N,C,N
CHK01,Y,E4,FO,1996-12-09,    ,SELT,Come & Shop,-110.24,110.24,\N,C,N
CHK01,Y,X,XX,1996-12-09,    ,8086,--- Transfer ---,400.00,-400.00,\N,D,N
CHK01,Y,E7,AR,1996-12-09,    ,SELT,Auto Repair Center,-68.33,68.33,Battery,C,N
CHK01,Y,E8,GF,1996-12-10,    ,SELT,Office Supplies Warehouse,-12.64,12.64,\N,C,N
CHK01,Y,E4,CA,1996-12-10,    ,8087,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1996-12-13,    ,SELT,P&Q's Market,-14.06,14.06,\N,C,N
CHK01,Y,E4,GA,1996-12-13,    ,SELT,Pump-It Gas,-15.38,15.38,\N,C,N
CHK01,Y,A,IS,1996-12-14,    ,PAYR,*** Deposit ***,1498.38,-1498.38,\N,D,N
CHK01,Y,E1,AI,1996-12-15,    ,SELT,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,E6,CL,1996-12-16,    ,SELT,Just Dresses,-9.99,9.99,\N,C,N
CHK01,Y,E4,FO,1996-12-16,    ,SELT,Come & Shop,-27.35,27.35,\N,C,N
CHK01,Y,E4,CA,1996-12-16,    ,1273,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E7,AR,1996-12-17,    ,SELT,Lubes-R-Us,-27.89,27.89,\N,C,N
CHK01,Y,E7,AR,1996-12-20,    ,SELT,Ron's Auto,-52.00,52.00,\N,C,N
CHK01,Y,E4,GA,1996-12-20,    ,SELT,Pump-It Gas,-12.00,12.00,\N,C,N
CHK01,Y,X,XX,1996-12-20,    ,SELT,CompuServe,-44.20,44.20,\N,C,N
CHK01,Y,E4,CA,1996-12-20,    ,2041,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1996-12-20,    ,SELT,Pump-It Gas,-17.58,17.58,\N,C,N
CHK01,Y,E6,CL,1996-12-24,    ,SELT,Major Department Store,-101.99,101.99,\N,C,N
CHK01,Y,E7,EY,1996-12-24,    ,SELT,Eye Kingdom,-228.95,228.95,\N,C,Y
CHK01,Y,E4,FO,1996-12-24,    ,SELT,P&Q's Market,-101.10,101.10,\N,C,N
CHK01,Y,E7,PT,1996-12-24,    ,SELT,Pets for You ,-37.22,37.22,\N,C,N
CHK01,Y,E7,AR,1996-12-24,    ,SELT,Auto World Supplies,-35.66,35.66,"Wax, etc.",C,N
CHK01,Y,X,XX,1996-12-24,    ,SELT,CompuServe,-28.82,28.82,\N,C,N
CHK01,Y,E4,GA,1996-12-26,    ,SELT,Pump-It Gas,-15.33,15.33,\N,C,N
CHK01,Y,A,II,1996-12-26,    ,    ,*** Interest ***,1.41,-1.41,\N,D,N
CHK01,Y,E4,GA,1996-12-27,    ,SELT,Pump-It Gas,-10.00,10.00,\N,C,N
CHK01,Y,E3,BC,1996-12-27,    ,    ,Bank Service Fee,-1.00,1.00,\N,W,N
CHK01,Y,E7,AR,1996-12-29,    ,SELT,Speedy Car Rental,-52.78,52.78,\N,C,N
CHK01,Y,E4,CA,1996-12-30,    ,4899,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,A,IS,1996-12-30,    ,PAYR,--- Deposit ---,1489.65,-1489.65,\N,D,N
CHK01,Y,E5,ME,1997-01-01,3459,    ,Dr.Stick-Em M.D.,-18.00,18.00,\N,C,Y
CHK01,Y,E1,CONDO,1997-01-01,3460,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,MG,1997-01-01,3461,    ,Pay-Me-First Mortgage Corp.,-900.00,900.00,\N,C,N
CHK01,Y,E1,GH,1997-01-01,3462,    ,Stay-Warm Gas Company,-28.24,28.24,\N,C,N
CHK01,Y,E1,PH,1997-01-01,3463,    ,Reach Out Telephone,-32.91,32.91,\N,C,N
CHK01,Y,E1,PH,1997-01-01,3464,    ,Cellular Phone Carriers,-34.87,34.87,\N,C,N
CHK01,Y,E7,HG,1997-01-01,    ,SELT,Bath Merchants,-60.86,60.86,Sheets,C,N
CHK01,Y,E1,WS,1997-01-01,3453,    ,Water/Sewer Dept.,-51.55,51.55,\N,C,N
CHK01,Y,E1,EC,1997-01-01,3454,    ,Bright Electric Light Plant,-61.73,61.73,\N,C,N
CHK01,Y,X,XX,1997-01-01,3456,    ,Fashion World,-57.48,57.48,\N,C,N
CHK01,Y,X,XX,1997-01-01,3458,    ,Discover,-87.71,87.71,\N,C,N
CHK01,Y,E4,GA,1997-01-02,    ,SELT,Pump-It Gas,-18.48,18.48,\N,C,N
CHK01,Y,E6,CL,1997-01-03,    ,SELT,Fashion World,-29.98,29.98,Tops,C,N
CHK01,Y,E6,CL,1997-01-03,    ,SELT,U-Save-With-Us,-19.87,19.87,\N,C,N
CHK01,Y,E4,FO,1997-01-04,    ,SELT,P&Q's Market,-19.31,19.31,\N,C,N
CHK01,Y,E5,ME,1997-01-06,    ,SELT,Brown's Pharmacy,-9.10,9.10,\N,C,Y
CHK01,Y,E4,CA,1997-01-07,    ,6411,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1997-01-08,    ,SELT,P&Q's Market,-58.60,58.60,\N,C,N
CHK01,Y,E4,GA,1997-01-08,    ,SELT,Pump-It Gas,-16.76,16.76,\N,C,N
CHK01,Y,E7,CO,1997-01-08,    ,SELT,Home Builder's Warehouse,-48.28,48.28,Wicker Table,C,N
CHK01,Y,E9,HF,1997-01-09,    ,SELT,D.W.T.,-6.28,6.28,\N,C,N
CHK01,Y,X,XX,1997-01-09,    ,7271,--- Transfer ---,250.00,-250.00,\N,D,N
CHK01,Y,E4,CA,1997-01-10,    ,7272,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1997-01-13,    ,SELT,Pump-It Gas,-16.72,16.72,\N,C,N
CHK01,Y,E1,AU,1997-01-13,3457,    ,Big Bank N.A.,-283.65,283.65,\N,C,N
CHK01,Y,E7,HG,1997-01-14,    ,SELT,Home Builder's Warehouse,-30.86,30.86,Plants,C,N
CHK01,Y,E1,AI,1997-01-15,    ,AUTO,Fender-Bender Auto Insurance,-88.00,88.00,\N,C,N
CHK01,Y,A,IS,1997-01-15,    ,PAYR,--- Deposit ---,1634.64,-1634.64,\N,D,N
CHK01,Y,E4,GA,1997-01-16,    ,SELT,Pump-It Gas,-17.00,17.00,\N,C,N
CHK01,Y,E4,CA,1997-01-16,    ,231,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E7,AR,1997-01-17,3465,    ,Bourget Garage,-35.00,35.00,\N,C,N
CHK01,Y,E4,GA,1997-01-17,    ,SELT,Pump-It Gas,-11.67,11.67,\N,C,N
CHK01,Y,E4,GA,1997-01-19,    ,SELT,Pump-It Gas,-14.45,14.45,\N,C,N
CHK01,Y,E7,BS,1997-01-20,    ,SELT,Office Supplies Warehouse,-42.98,42.98,\N,C,N
CHK01,Y,E4,FO,1997-01-20,    ,SELT,P&Q's Market,-51.51,51.51,\N,C,N
CHK01,Y,E7,AR,1997-01-21,    ,SELT,Ron's Auto,-163.34,163.34,\N,C,N
CHK01,Y,E7,AR,1997-01-21,    ,SELT,Speedy Car Rental,-79.02,79.02,\N,C,N
CHK01,Y,E4,CA,1997-01-21,    ,1704,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,GA,1997-01-21,    ,SELT,Pump-It Gas,-19.02,19.02,\N,C,N
CHK01,Y,E4,CA,1997-01-24,    ,2590,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,FO,1997-01-25,    ,SELT,P&Q's Market,-22.52,22.52,\N,C,N
CHK01,Y,X,XX,1997-01-25,    ,SELT,CompuServe,-6.40,6.40,\N,C,N
CHK01,Y,A,II,1997-01-25,    ,    ,*** Interest ***,1.57,-1.57,\N,D,N
CHK01,Y,E3,BC,1997-01-26,    ,    ,Bank Monthly Fee,-1.00,1.00,\N,W,N
CHK01,Y,E4,GA,1997-01-26,    ,SELT,Pump-It Gas,-17.17,17.17,\N,C,N
CHK01,Y,E4,CA,1997-01-28,    ,3855,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1997-01-29,    ,SELT,P&Q's Market,-10.26,10.26,\N,C,N
CHK01,Y,E4,GA,1997-01-29,    ,SELT,Pump-It Gas,-15.45,15.45,\N,C,N
CHK01,Y,A,IS,1997-01-31,    ,PAYR,--- Deposit ---,1634.64,-1634.64,\N,D,N
CHK01,Y,E1,MG,1997-02-01,3466,    ,Pay-Me-First Mortgage Corp.,-822.62,822.62,\N,C,N
CHK01,Y,E1,CONDO,1997-02-01,3467,    ,Home Sweet Home Condo Trust,-166.00,166.00,\N,C,N
CHK01,Y,E1,GH,1997-02-01,3468,    ,Stay-Warm Gas Company,-25.40,25.40,\N,C,N
CHK01,Y,E1,PH,1997-02-01,3469,    ,Reach Out Telephone,-63.69,63.69,\N,C,N
CHK01,Y,E7,AR,1997-02-01,    ,SELT,Speedy Car Rental,26.24,-26.24,\N,C,N
CHK01,Y,E1,EC,1997-02-01,3470,    ,Bright Electric Light Plant,-82.90,82.90,\N,C,N
CHK01,Y,E4,CA,1997-02-01,    ,4928,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E9,BE,1997-02-02,    ,SELT,It's You Hair Salon,-15.00,15.00,\N,C,N
CHK01,Y,E4,FO,1997-02-03,    ,SELT,P&Q's Market,-43.52,43.52,\N,C,N
CHK01,Y,X,XX,1997-02-04,    ,    ,CompuServe,-35.50,35.50,\N,C,N
CHK01,Y,E6,CL,1997-02-05,    ,SELT,Major Department Store,-34.58,34.58,\N,C,N
CHK01,Y,E4,GA,1997-02-05,    ,SELT,Pump-It Gas,-17.09,17.09,\N,C,N
CHK01,Y,E6,ET,1997-02-06,    ,SELT,Musak & You,-17.83,17.83,Tape / Storage Case,C,N
CHK01,Y,E6,CL,1997-02-06,    ,SELT,Fashion World,-23.00,23.00,Dress,C,N
CHK01,Y,E7,AR,1997-02-07,    ,SELT,Pump-It Gas,-5.00,5.00,Brake Light,C,N
CHK01,Y,E4,CA,1997-02-08,    ,6820,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,X,XX,1997-02-09,    ,7248,--- Deposit ---,78.87,-78.87,\N,D,N
CHK01,Y,E4,GA,1997-02-09,    ,SELT,Pump-It Gas,-16.17,16.17,\N,C,N
CHK01,Y,E6,CL,1997-02-12,    ,SELT,Major Department Store,-28.09,28.09,Wallet,C,N
CHK01,Y,E8,GF,1997-02-12,    ,SELT,Cable-Vision,-39.95,39.95,\N,C,N
CHK01,Y,X,XX,1997-02-12,8058,    ,--- Deposit ---,72.30,-72.30,\N,D,N
CHK01,Y,E4,CA,1997-02-12,    ,7944,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,CA,1997-02-12,    ,7945,--- Withdrawal ---,-80.00,80.00,\N,W,N
CHK01,Y,E1,PH,1997-02-15,3472,    ,Cellular Phone Carriers,-49.46,49.46,\N,C,N
CHK01,Y,E4,GA,1997-02-15,    ,SELT,Pump-It Gas,-17.75,17.75,\N,C,N
CHK01,Y,E1,AI,1997-02-15,    ,AUTO,Fender-Bender Auto Insurance,-77.20,77.20,\N,C,N
CHK01,Y,A,IS,1997-02-15,    ,PAYR,--- Deposit ---,1634.65,-1634.65,\N,D,N
CHK01,Y,E5,ME,1997-02-16,3473,    ,Ronald Sayah M.D.,-17.70,17.70,\N,C,Y
CHK01,Y,X,XX,1997-02-18,3475,    ,*** VOID ***,0,0,\N,C,N
CHK01,Y,X,XX,1997-02-18,3476,    ,Fashion World,-0.84,0.84,\N,C,N
CC02,Y,E6,CL,1997-02-19,    ,    ,"Jeans, Etc.",22.07,22.07,\N,C,N
CHK01,Y,E7,HG,1997-02-19,    ,SELT,Frames-R-Us,-88.15,88.15,\N,C,N
CHK01,Y,E3,BC,1997-02-20,    ,444,Bank Service Fee,-1.50,1.50,\N,W,N
CHK01,Y,E4,CA,1997-02-20,    ,444,--- Withdrawal ---,-20.00,20.00,\N,W,N
CHK01,Y,E4,GA,1997-02-21,    ,SELT,Pump-It Gas,-20.00,20.00,\N,C,N
CHK01,Y,E4,CA,1997-02-21,    ,1339,--- Withdrawal ---,-60.00,60.00,\N,W,N
CHK01,Y,E4,FO,1997-02-24,    ,SELT,P&Q's Market,-10.73,10.73,\N,C,N
CHK01,Y,A,II,1997-02-25,    ,    ,*** Interest ***,1.97,-1.97,\N,D,N
CHK01,Y,E7,CO,1997-02-26,    ,SELT,Home Builder's Warehouse,-14.62,14.62,\N,C,N
CHK01,Y,E7,CO,1997-02-26,    ,SELT,Home Builder's Warehouse,-7.79,7.79,\N,C,N
CHK01,Y,E4,FO,1997-02-27,    ,SELT,P&Q's Market,-94.41,94.41,\N,C,N
CHK01,Y,E4,CA,1997-02-27,    ,3181,--- Withdrawal ---,-40.00,40.00,\N,W,N
CHK01,Y,E4,GA,1997-02-27,    ,SELT,Pump-It Gas,-20.00,20.00,\N,C,N
CHK01,Y,E7,HG,1997-02-28,    ,SELT,Frames-R-Us,-19.90,19.90,Picture Frame,C,N
CHK01,Y,E7,CO,1997-02-28,    ,SELT,Home Builder's Warehouse,-18.48,18.48,\N,C,N
CHK01,Y,E3,BC,1997-02-28,    ,    ,Bank Monthly Fee,-1.00,1.00,\N,W,N
CHK01,Y,A,IS,1997-02-28,    ,PAYR,--- Deposit ---,1634.64,-1634.64,\N,D,N
\.

COPY check_budget (exp_category1, exp_category2, month, year, month_budget, year_budget) FROM STDIN WITH (FORMAT csv, NULL '\N');
E3,AF,3,1998,35.00,35.00
E3,AF,4,1998,35.00,35.00
E3,AF,5,1998,35.00,35.00
E3,AF,6,1998,35.00,35.00
E3,AF,7,1998,35.00,35.00
E3,AF,8,1998,35.00,35.00
E3,AF,9,1998,35.00,35.00
E3,AF,10,1998,35.00,35.00
E3,AF,11,1998,35.00,35.00
E3,AF,12,1998,35.00,35.00
E4,FO,1,1998,800.00,800.00
E4,FO,2,1998,800.00,800.00
E4,FO,3,1998,800.00,800.00
E4,FO,4,1998,800.00,800.00
E4,FO,5,1998,800.00,800.00
E4,FO,6,1998,800.00,800.00
E4,FO,7,1998,800.00,800.00
E4,FO,8,1998,800.00,800.00
E4,FO,9,1998,800.00,800.00
E4,FO,10,1998,800.00,800.00
E4,FO,11,1998,800.00,800.00
E4,FO,12,1998,800.00,800.00
E5,ME,1,1998,100.00,100.00
E5,ME,2,1998,100.00,100.00
E5,ME,3,1998,100.00,100.00
E5,ME,4,1998,100.00,100.00
E5,ME,5,1998,100.00,100.00
E5,ME,6,1998,100.00,100.00
E5,ME,7,1998,100.00,100.00
E5,ME,8,1998,100.00,100.00
E5,ME,9,1998,100.00,100.00
E5,ME,10,1998,100.00,100.00
E5,ME,11,1998,100.00,100.00
E5,ME,12,1998,100.00,100.00
E6,CL,1,1998,250.00,250.00
E6,CL,2,1998,250.00,250.00
E6,CL,3,1998,250.00,250.00
E6,CL,4,1998,250.00,250.00
E6,CL,5,1998,250.00,250.00
E6,CL,6,1998,250.00,250.00
E6,CL,7,1998,250.00,250.00
E1,MG,1,1998,1800.00,1800.00
E1,MG,2,1998,1800.00,1800.00
E1,MG,3,1998,1800.00,1800.00
E1,MG,4,1998,1800.00,1800.00
E1,MG,5,1998,1800.00,1800.00
E1,MG,6,1998,1800.00,1800.00
E1,MG,7,1998,1800.00,1800.00
E1,MG,8,1998,1800.00,1800.00
E1,MG,9,1998,1800.00,1800.00
E1,MG,10,1998,1800.00,1800.00
E1,MG,11,1998,1800.00,1800.00
E1,MG,12,1998,1800.00,1800.00
E3,AF,1,1998,35.00,35.00
E3,AF,2,1998,35.00,35.00
E1,MG,1,1996,1600.00,1600.00
E1,MG,2,1996,1600.00,1600.00
E1,MG,3,1996,1600.00,1600.00
E1,MG,4,1996,1600.00,1600.00
E1,MG,5,1996,1600.00,1600.00
E1,MG,6,1996,1600.00,1600.00
E1,MG,7,1996,1600.00,1600.00
E1,MG,8,1996,1600.00,1600.00
E1,MG,9,1996,1600.00,1600.00
E1,MG,10,1996,1600.00,1600.00
E1,MG,11,1996,1600.00,1600.00
E1,MG,12,1996,1600.00,1600.00
E3,AF,1,1996,30.00,30.00
E3,AF,2,1996,30.00,30.00
E3,AF,3,1996,30.00,30.00
E3,AF,4,1996,30.00,30.00
E3,AF,5,1996,30.00,30.00
E3,AF,6,1996,30.00,30.00
E3,AF,7,1996,30.00,30.00
E3,AF,8,1996,30.00,30.00
E3,AF,9,1996,30.00,30.00
E3,AF,10,1996,30.00,30.00
E3,AF,11,1996,30.00,30.00
E3,AF,12,1996,30.00,30.00
E4,FO,1,1996,600.00,600.00
E4,FO,2,1996,600.00,600.00
E4,FO,3,1996,600.00,600.00
E4,FO,4,1996,600.00,600.00
E4,FO,5,1996,600.00,600.00
E4,FO,6,1996,600.00,600.00
E4,FO,7,1996,600.00,600.00
E4,FO,8,1996,600.00,600.00
E4,FO,9,1996,600.00,600.00
E4,FO,10,1996,600.00,600.00
E4,FO,11,1996,600.00,600.00
E4,FO,12,1996,600.00,600.00
E5,ME,1,1996,100.00,100.00
E5,ME,2,1996,100.00,100.00
E5,ME,3,1996,100.00,100.00
E5,ME,4,1996,100.00,100.00
E5,ME,5,1996,100.00,100.00
E5,ME,6,1996,100.00,100.00
E5,ME,7,1996,100.00,100.00
E5,ME,8,1996,100.00,100.00
E5,ME,9,1996,100.00,100.00
E5,ME,10,1996,100.00,100.00
E5,ME,11,1996,100.00,100.00
E5,ME,12,1996,100.00,100.00
E6,CL,1,1996,200.00,200.00
E6,CL,2,1996,200.00,200.00
E6,CL,3,1996,200.00,200.00
E6,CL,4,1996,200.00,200.00
E6,CL,5,1996,200.00,200.00
E6,CL,6,1996,200.00,200.00
E6,CL,7,1996,200.00,200.00
E6,CL,8,1996,200.00,200.00
E6,CL,9,1996,200.00,200.00
E6,CL,10,1996,200.00,200.00
E6,CL,11,1996,200.00,200.00
E6,CL,12,1996,200.00,200.00
E7,CO,1,1996,200.00,200.00
E7,CO,2,1996,200.00,200.00
E7,CO,3,1996,200.00,200.00
E7,CO,4,1996,200.00,200.00
E7,CO,5,1996,200.00,200.00
E7,CO,6,1996,200.00,200.00
E7,CO,7,1996,200.00,200.00
E7,CO,8,1996,200.00,200.00
E7,CO,9,1996,200.00,200.00
E7,CO,10,1996,200.00,200.00
E7,CO,11,1996,200.00,200.00
E7,CO,12,1996,200.00,200.00
E8,GF,1,1996,40.00,40.00
E8,GF,2,1996,40.00,40.00
E8,GF,3,1996,40.00,40.00
E8,GF,4,1996,40.00,40.00
E8,GF,5,1996,40.00,40.00
E8,GF,6,1996,40.00,40.00
E8,GF,7,1996,40.00,40.00
E8,GF,8,1996,40.00,40.00
E8,GF,9,1996,40.00,40.00
E8,GF,10,1996,40.00,40.00
E8,GF,11,1996,150.00,150.00
E8,GF,12,1996,150.00,150.00
E9,HF,1,1996,50.00,50.00
E9,HF,2,1996,50.00,50.00
E9,HF,3,1996,50.00,50.00
E9,HF,4,1996,50.00,50.00
E9,HF,5,1996,50.00,50.00
E9,HF,6,1996,50.00,50.00
E9,HF,7,1996,50.00,50.00
E9,HF,8,1996,50.00,50.00
E9,HF,9,1996,50.00,50.00
E9,HF,10,1996,50.00,50.00
E9,HF,12,1996,50.00,50.00
E9,HF,11,1996,50.00,50.00
E1,MG,1,1997,1600.00,1600.00
E1,MG,2,1997,1600.00,1600.00
E1,MG,3,1997,1600.00,1600.00
E1,MG,4,1997,1600.00,1600.00
E1,MG,5,1997,1600.00,1600.00
E1,MG,6,1997,1600.00,1600.00
E1,MG,7,1997,1600.00,1600.00
E1,MG,8,1997,1600.00,1600.00
E1,MG,9,1997,1600.00,1600.00
E1,MG,10,1997,1600.00,1600.00
E1,MG,11,1997,1600.00,1600.00
E1,MG,12,1997,1600.00,1600.00
E3,AF,1,1997,30.00,30.00
E3,AF,2,1997,30.00,30.00
E3,AF,3,1997,30.00,30.00
E3,AF,4,1997,30.00,30.00
E3,AF,5,1997,30.00,30.00
E3,AF,6,1997,30.00,30.00
E3,AF,7,1997,30.00,30.00
E3,AF,8,1997,30.00,30.00
E3,AF,9,1997,30.00,30.00
E3,AF,10,1997,30.00,30.00
E3,AF,11,1997,30.00,30.00
E3,AF,12,1997,30.00,30.00
E4,FO,1,1997,600.00,600.00
E4,FO,2,1997,600.00,600.00
E4,FO,3,1997,600.00,600.00
E4,FO,4,1997,600.00,600.00
E4,FO,5,1997,600.00,600.00
E4,FO,6,1997,600.00,600.00
E4,FO,7,1997,600.00,600.00
E4,FO,8,1997,600.00,600.00
E4,FO,9,1997,600.00,600.00
E4,FO,10,1997,600.00,600.00
E4,FO,11,1997,600.00,600.00
E4,FO,12,1997,600.00,600.00
E5,ME,1,1997,100.00,100.00
E5,ME,2,1997,100.00,100.00
E5,ME,3,1997,100.00,100.00
E5,ME,4,1997,100.00,100.00
E5,ME,5,1997,100.00,100.00
E5,ME,6,1997,100.00,100.00
E5,ME,7,1997,100.00,100.00
E5,ME,8,1997,100.00,100.00
E5,ME,9,1997,100.00,100.00
E5,ME,10,1997,100.00,100.00
E5,ME,11,1997,100.00,100.00
E5,ME,12,1997,100.00,100.00
E6,CL,1,1997,200.00,200.00
E6,CL,2,1997,200.00,200.00
E6,CL,3,1997,200.00,200.00
E6,CL,4,1997,200.00,200.00
E6,CL,5,1997,200.00,200.00
E6,CL,6,1997,200.00,200.00
E6,CL,7,1997,200.00,200.00
E6,CL,8,1997,200.00,200.00
E6,CL,9,1997,200.00,200.00
E6,CL,10,1997,200.00,200.00
E6,CL,11,1997,200.00,200.00
E6,CL,12,1997,200.00,200.00
E7,CO,1,1997,200.00,200.00
E7,CO,2,1997,200.00,200.00
E7,CO,3,1997,200.00,200.00
E7,CO,4,1997,200.00,200.00
E7,CO,5,1997,200.00,200.00
E7,CO,6,1997,200.00,200.00
E7,CO,7,1997,200.00,200.00
E7,CO,8,1997,200.00,200.00
E7,CO,9,1997,200.00,200.00
E7,CO,10,1997,200.00,200.00
E7,CO,11,1997,200.00,200.00
E7,CO,12,1997,200.00,200.00
E8,GF,1,1997,40.00,40.00
E8,GF,2,1997,40.00,40.00
E8,GF,3,1997,40.00,40.00
E8,GF,4,1997,40.00,40.00
E8,GF,5,1997,40.00,40.00
E8,GF,6,1997,40.00,40.00
E8,GF,7,1997,40.00,40.00
E8,GF,8,1997,40.00,40.00
E8,GF,9,1997,40.00,40.00
E8,GF,10,1997,40.00,40.00
E8,GF,11,1997,150.00,150.00
E8,GF,12,1997,150.00,150.00
E9,HF,1,1997,50.00,50.00
E9,HF,2,1997,50.00,50.00
E9,HF,3,1997,50.00,50.00
E9,HF,4,1997,50.00,50.00
E9,HF,5,1997,50.00,50.00
E9,HF,6,1997,50.00,50.00
E9,HF,7,1997,50.00,50.00
E9,HF,8,1997,50.00,50.00
E9,HF,9,1997,50.00,50.00
E9,HF,10,1997,50.00,50.00
E9,HF,11,1997,50.00,50.00
E9,HF,12,1997,50.00,50.00
E6,CL,8,1998,250.00,250.00
E6,CL,9,1998,250.00,250.00
E6,CL,10,1998,250.00,250.00
E6,CL,11,1998,250.00,250.00
E6,CL,12,1998,250.00,250.00
E7,CO,1,1998,200.00,200.00
E7,CO,2,1998,200.00,200.00
E7,CO,3,1998,200.00,200.00
E7,CO,4,1998,200.00,200.00
E7,CO,5,1998,200.00,200.00
E7,CO,6,1998,200.00,200.00
E7,CO,7,1998,200.00,200.00
E7,CO,8,1998,200.00,200.00
E7,CO,9,1998,200.00,200.00
E7,CO,10,1998,200.00,200.00
E7,CO,11,1998,200.00,200.00
E7,CO,12,1998,200.00,200.00
E8,GF,1,1998,40.00,40.00
E8,GF,2,1998,40.00,40.00
E8,GF,3,1998,40.00,40.00
E8,GF,4,1998,40.00,40.00
E8,GF,5,1998,40.00,40.00
E8,GF,6,1998,40.00,40.00
E8,GF,7,1998,40.00,40.00
E8,GF,8,1998,40.00,40.00
E8,GF,9,1998,40.00,40.00
E8,GF,10,1998,40.00,40.00
E8,GF,11,1998,400.00,400.00
E8,GF,12,1998,400.00,400.00
E9,HF,1,1998,50.00,50.00
E9,HF,2,1998,50.00,50.00
E9,HF,3,1998,50.00,50.00
E9,HF,4,1998,50.00,50.00
E9,HF,5,1998,50.00,50.00
E9,HF,6,1998,50.00,50.00
E9,HF,7,1998,50.00,50.00
E9,HF,8,1998,50.00,50.00
E9,HF,9,1998,50.00,50.00
E9,HF,10,1998,50.00,50.00
E9,HF,11,1998,50.00,50.00
E9,HF,12,1998,50.00,50.00
\.

COPY check_recurring (account_code, exp_category1, exp_category2, last_posting_date, frequency, pay_date1, pay_date2, description, trans_amount, memo_fld, post_type, tax_exempt, notification_days) FROM STDIN WITH (FORMAT csv, NULL '\N');
CHK01,E1,EC,1996-05-01,M,01,15,Bright Electric Light Plant,50.00,Electric Bill,C,N,5
CHK01,E1,PH,1996-05-01,M,01,15,Cellular Phone Carriers,35.00,Cell Phone,C,N,5
CHK01,E1,AI,1996-05-15,M,15,15,Fender-Bender Auto Insurance,129.00,Auto Insurance,C,N,5
CHK01,E1,CONDO,1996-05-01,M,01,15,Home Sweet Home Condo Trust,166.00,Condo Maintenance,C,N,5
CHK01,E1,MG,1996-05-01,M,01,15,Pay-Me-First Mortgage Corp.,900.00,Mortgage,C,N,5
CHK01,E1,PH,1996-05-01,M,01,15,Reach Out Telephone,30.00,Phone Bill,C,N,5
CHK01,E1,GH,1996-05-01,M,01,15,Stay-Warm Gas Company,45.00,Gas Bill,C,N,5
CHK01,E1,WS,1996-03-15,S,0115,0715,Water/Sewer Dept.,150.00,Water / twice a year,C,N,5
CHK01,A,IS,1996-05-15,B,15,30,*** Deposit ***,1634.75,Paycheck,D,N,5
\.

DO $$
BEGIN
    IF NOT (SELECT count(*) = 103 AND sum(acct_balance) = 243642.67 FROM check_codes) THEN
        RAISE EXCEPTION 'Unexpected imported data in check_codes';
    END IF;
    IF NOT (SELECT count(*) = 301 AND sum(trans_amount) = 6659.77 AND sum(exp_amount) = 8286.09 FROM check_detail) THEN
        RAISE EXCEPTION 'Unexpected imported data in check_detail';
    END IF;
    IF NOT (SELECT count(*) = 900 AND sum(trans_amount) = 3763.09 AND sum(exp_amount) = -3166.59 FROM check_history) THEN
        RAISE EXCEPTION 'Unexpected imported data in check_history';
    END IF;
    IF NOT (SELECT count(*) = 288 AND sum(month_budget) = 108140.00 AND sum(year_budget) = 108140.00 FROM check_budget) THEN
        RAISE EXCEPTION 'Unexpected imported data in check_budget';
    END IF;
    IF NOT (SELECT count(*) = 9 AND sum(trans_amount) = 3139.75 FROM check_recurring) THEN
        RAISE EXCEPTION 'Unexpected imported data in check_recurring';
    END IF;
END;
$$;

COMMIT;

SELECT current_database() AS database_name, current_setting('server_encoding') AS encoding;
SELECT 'check_codes' AS table_name, count(*) AS rows, 'acct_balance' AS amount_column, sum(acct_balance) AS amount FROM check_codes
UNION ALL
SELECT 'check_detail' AS table_name, count(*) AS rows, 'trans_amount' AS amount_column, sum(trans_amount) AS amount FROM check_detail
UNION ALL
SELECT 'check_history' AS table_name, count(*) AS rows, 'trans_amount' AS amount_column, sum(trans_amount) AS amount FROM check_history
UNION ALL
SELECT 'check_budget' AS table_name, count(*) AS rows, 'month_budget' AS amount_column, sum(month_budget) AS amount FROM check_budget
UNION ALL
SELECT 'check_recurring' AS table_name, count(*) AS rows, 'trans_amount' AS amount_column, sum(trans_amount) AS amount FROM check_recurring
ORDER BY table_name;
SELECT min(posting_date) AS first_posting, max(posting_date) AS last_posting FROM check_detail;
