CREATE TABLE [dbo].[JobAlertLocationTxn] (
    [JobAlertLocationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [JobAlertMasterID]      INT              NOT NULL,
    [ZIPCode]               NVARCHAR (30)    NULL,
    [CityID]                INT              NULL,
    [StateID]               INT              NULL,
    [CountryID]             INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobAlertLocationTxn] PRIMARY KEY CLUSTERED ([JobAlertLocationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobAlertLocationTxn_JobAlertMaster1] FOREIGN KEY ([JobAlertMasterID]) REFERENCES [dbo].[JobAlertMaster] ([JobAlertMasterID])
);


GO

