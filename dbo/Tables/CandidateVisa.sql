CREATE TABLE [dbo].[CandidateVisa] (
    [CandidateVisaID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VisaID]          INT              NOT NULL,
    [VisaExpiryDate]  DATETIME         NULL,
    [CandidateID]     INT              NOT NULL,
    [VisaNote]        VARCHAR (500)    NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CandidateVisa_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    [CreatedBy]       INT              NULL,
    [CreatedDate]     DATETIME         DEFAULT (getdate()) NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    CONSTRAINT [PK_CandidateVisa] PRIMARY KEY CLUSTERED ([CandidateVisaID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateVisa_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateVisa_VisaMaster] FOREIGN KEY ([VisaID]) REFERENCES [dbo].[VisaMaster] ([VisaID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateVisa_CandidateID]
    ON [dbo].[CandidateVisa]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

