CREATE TABLE [dbo].[ClientLocationSalaryTxn] (
    [ClientLocationSalaryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [StateID]                   INT              NOT NULL,
    [CityID]                    INT              NULL,
    [ISSalaryVisible]           BIT              NOT NULL,
    [CreateBy]                  INT              NOT NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [ModifiedBy]                INT              NULL,
    [ModifiedDate]              DATETIME         NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientLocationSalaryTxn] PRIMARY KEY CLUSTERED ([ClientLocationSalaryTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

