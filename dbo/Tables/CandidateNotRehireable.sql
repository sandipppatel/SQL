CREATE TABLE [dbo].[CandidateNotRehireable] (
    [CandidateNotRehireableID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [Comment]                  VARCHAR (500)    NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_CandidateNotRehireable_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_CandidateNotRehireable] PRIMARY KEY CLUSTERED ([CandidateNotRehireableID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateNotRehireable_Candidatemaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

