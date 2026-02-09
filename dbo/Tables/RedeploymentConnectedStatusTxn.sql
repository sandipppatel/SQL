CREATE TABLE [dbo].[RedeploymentConnectedStatusTxn] (
    [RedeploymentConnectedStatusTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ConnectedStatusID]                INT              NULL,
    [OfferAcceptedID]                  INT              NULL,
    [CreatedBy]                        INT              NULL,
    [CreatedDate]                      DATETIME         CONSTRAINT [DF_RedeploymentConnectedStatusTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [CompanyID]                        TINYINT          CONSTRAINT [DF_RedeploymentConnectedStatusTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RedeploymentConnectedStatusTxn] PRIMARY KEY CLUSTERED ([RedeploymentConnectedStatusTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RedeploymentConnectedStatusTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID])
);


GO

