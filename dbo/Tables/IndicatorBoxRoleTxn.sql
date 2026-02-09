CREATE TABLE [dbo].[IndicatorBoxRoleTxn] (
    [IndicatorBoxRoleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              INT              NULL,
    [Email]                 VARCHAR (250)    NOT NULL,
    [IndicatorBoxRole]      INT              NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_IndicatorBoxRoleTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IndicatorBoxRoleTxn] PRIMARY KEY CLUSTERED ([IndicatorBoxRoleTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

