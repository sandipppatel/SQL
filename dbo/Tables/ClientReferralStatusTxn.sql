CREATE TABLE [dbo].[ClientReferralStatusTxn] (
    [ClientReferralStatusID]           INT              IDENTITY (1, 1) NOT NULL,
    [ClientReferralTxnId]              INT              NULL,
    [AssociatedEmployerStatusMasterID] INT              NULL,
    [Comments]                         NVARCHAR (1000)  NULL,
    [CreatedBy]                        INT              NULL,
    [CreatedDate]                      DATETIME         NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ClientReferralStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

