CREATE TABLE [dbo].[SupportProviderCertificationTxn] (
    [SupportProviderCertificationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CertificationsID]                  INT              NOT NULL,
    [SupportProviderID]                 INT              NOT NULL,
    [CreatedBy]                         INT              NULL,
    [CreatedDate]                       DATETIME         NULL,
    [ModifiedBy]                        INT              NULL,
    [ModifiedDate]                      DATETIME         NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportProviderCertificationTxn] PRIMARY KEY CLUSTERED ([SupportProviderCertificationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderCertificationTxn_CertificationsMaster] FOREIGN KEY ([CertificationsID]) REFERENCES [dbo].[CertificationsMaster] ([CertificationsID]),
    CONSTRAINT [FK_SupportProviderCertificationTxn_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID])
);


GO

