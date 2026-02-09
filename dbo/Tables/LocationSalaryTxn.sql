CREATE TABLE [dbo].[LocationSalaryTxn] (
    [LocationSalaryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CountryID]           INT              NOT NULL,
    [StateID]             INT              NOT NULL,
    [CityID]              INT              NOT NULL,
    [IsSalaryVisible]     BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_LocationSalaryTxn] PRIMARY KEY CLUSTERED ([LocationSalaryTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID])
);


GO

