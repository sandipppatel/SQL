CREATE TABLE [dbo].[ClientReferralTxn] (
    [ClientReferralTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]            INT              NOT NULL,
    [ReferredByCompanyID] INT              NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_ClientReferralTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]           INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [IsActive]            BIT              NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [UserID]              INT              NULL,
    CONSTRAINT [PK_ClientReferralTxn] PRIMARY KEY CLUSTERED ([ClientReferralTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientReferralTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

