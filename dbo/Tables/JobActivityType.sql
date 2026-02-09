CREATE TABLE [dbo].[JobActivityType] (
    [JobActivityTypeID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [JobActivityTypeText] VARCHAR (50)     NULL,
    [SetColor]            VARCHAR (15)     NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_JobActivityType_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [SetOrder]            TINYINT          NULL,
    CONSTRAINT [PK_JobActivityType] PRIMARY KEY CLUSTERED ([JobActivityTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

