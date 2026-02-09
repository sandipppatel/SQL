CREATE TABLE [dbo].[SupportProviderJobAlertFrequencyTxn] (
    [SupportProviderJobAlertFrequencyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SupportProviderJobAlertID]             INT              NOT NULL,
    [Frequency]                             VARCHAR (50)     NOT NULL,
    [FrequencyDay]                          VARCHAR (50)     NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderJobAlertFrequencyTxn] PRIMARY KEY CLUSTERED ([SupportProviderJobAlertFrequencyTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderJobAlertFrequencyTxn_SupportProviderJobAlert] FOREIGN KEY ([SupportProviderJobAlertID]) REFERENCES [dbo].[SupportProviderJobAlert] ([SupportProviderJobAlertID])
);


GO

