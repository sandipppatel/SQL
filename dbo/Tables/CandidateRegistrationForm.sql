CREATE TABLE [dbo].[CandidateRegistrationForm] (
    [CandidateRegistrationID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NULL,
    [AttachmentName]          VARCHAR (300)    NULL,
    [AttachedDocument]        VARBINARY (MAX)  NULL,
    [DocumentExtension]       VARCHAR (10)     NULL,
    [DocumentType]            VARCHAR (255)    NULL,
    [CreatedModifiedDate]     DATETIME         NULL,
    [CompanyID]               INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRegistrationForm] PRIMARY KEY CLUSTERED ([CandidateRegistrationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateRegistrationForm_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

