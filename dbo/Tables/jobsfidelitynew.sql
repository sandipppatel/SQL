CREATE TABLE [dbo].[jobsfidelitynew] (
    [function]        VARCHAR (5000)   NULL,
    [title]           VARCHAR (5000)   NULL,
    [primary_city]    VARCHAR (5000)   NULL,
    [primary_state]   VARCHAR (5000)   NULL,
    [primary_zip]     VARCHAR (5000)   NULL,
    [primary_country] VARCHAR (5000)   NULL,
    [primary_address] VARCHAR (5000)   NULL,
    [description]     VARCHAR (MAX)    NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

