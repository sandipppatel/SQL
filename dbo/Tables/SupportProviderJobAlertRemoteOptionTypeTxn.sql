CREATE TABLE [dbo].[SupportProviderJobAlertRemoteOptionTypeTxn] (
    [SupportProviderJobAlertRemoteOptionTypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderJobAlertID]                    INT              NOT NULL,
    [RemoteOptionTypeID]                           INT              NOT NULL,
    [LinkID]                                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SupportProviderJobAlertRemoteOptionTypeTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SupportProviderJobAlertRemoteOptionTypeTxn_RemoteOptionTypeMaster] FOREIGN KEY ([RemoteOptionTypeID]) REFERENCES [dbo].[RemoteOptionTypeMaster] ([RemoteOptionTypeID]),
    CONSTRAINT [FK_SupportProviderJobAlertRemoteOptionTypeTxn_SupportProviderJobAlert] FOREIGN KEY ([SupportProviderJobAlertID]) REFERENCES [dbo].[SupportProviderJobAlert] ([SupportProviderJobAlertID])
);


GO

