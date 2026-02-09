CREATE TABLE [dbo].[EventSummitCandidateResume] (
    [EventSummitCandidateResumeID] INT              IDENTITY (1, 1) NOT NULL,
    [FileName]                     VARCHAR (300)    NULL,
    [FileExtension]                VARCHAR (10)     NULL,
    [FileType]                     VARCHAR (255)    NULL,
    [FileContent]                  VARBINARY (MAX)  NOT NULL,
    [ResumeContent]                VARCHAR (MAX)    NULL,
    [CreatedDate]                  DATETIME         NULL,
    [EventSummitRegistrationID]    INT              NOT NULL,
    [CompanyID]                    INT              NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventSummitCandidateResume] PRIMARY KEY CLUSTERED ([EventSummitCandidateResumeID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EventSummitCandidateResume_EventSummitRegistration] FOREIGN KEY ([EventSummitRegistrationID]) REFERENCES [dbo].[EventSummitRegistration] ([EventSummitRegistrationID])
);


GO

