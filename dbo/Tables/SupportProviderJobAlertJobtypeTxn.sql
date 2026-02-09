CREATE TABLE [dbo].[SupportProviderJobAlertJobtypeTxn] (
    [SupportProviderJobAlertJobtypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderJobAlertID]           INT              NOT NULL,
    [JobTypeID]                           INT              NOT NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderJobAlertJobtypeTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderJobAlertJobtypeTxn_JobtypeMaster] FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID]),
    CONSTRAINT [FK_SupportProviderJobAlertJobtypeTxn_SupportProviderJobAlert] FOREIGN KEY ([SupportProviderJobAlertID]) REFERENCES [dbo].[SupportProviderJobAlert] ([SupportProviderJobAlertID])
);


GO

