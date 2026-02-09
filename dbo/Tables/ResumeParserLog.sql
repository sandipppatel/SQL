CREATE TABLE [dbo].[ResumeParserLog] (
    [ResumeParserLogID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]       INT            NOT NULL,
    [CandidateResumeID] INT            NOT NULL,
    [Status]            NVARCHAR (50)  NOT NULL,
    [Description]       NVARCHAR (MAX) NULL,
    [CreatedDate]       DATETIME       CONSTRAINT [DF_ResumeParserLog_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]         INT            NOT NULL,
    [UpdatedDate]       DATETIME       NULL,
    [UpdatedBy]         INT            NULL,
    CONSTRAINT [PK_ResumeParserLog] PRIMARY KEY CLUSTERED ([ResumeParserLogID] ASC) WITH (FILLFACTOR = 95)
);


GO

