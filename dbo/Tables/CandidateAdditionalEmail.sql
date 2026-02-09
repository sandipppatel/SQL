CREATE TABLE [dbo].[CandidateAdditionalEmail] (
    [AdditionalEmailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]       INT              NOT NULL,
    [AdditionalEmail]   VARCHAR (255)    NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_CandidateAdditionalEmail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateAdditionalEmail] PRIMARY KEY CLUSTERED ([AdditionalEmailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateAdditionalEmail_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[CandidateAdditionalEmail]
    ([AdditionalEmail] LANGUAGE 1033)
    KEY INDEX [PK_CandidateAdditionalEmail]
    ON [CandidateMasterCatalog];


GO

