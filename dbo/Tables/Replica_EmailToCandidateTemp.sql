CREATE TABLE [dbo].[Replica_EmailToCandidateTemp] (
    [EmailToCandidateID] INT              IDENTITY (1, 1) NOT NULL,
    [FromEmailID]        INT              NULL,
    [EmailTo]            VARCHAR (MAX)    NULL,
    [EmailSubject]       VARCHAR (MAX)    NULL,
    [EmailBody]          VARCHAR (MAX)    NULL,
    [EmailSentDate]      DATETIME         NULL,
    [EmailSentTypeID]    INT              NULL,
    [RequirementID]      INT              NULL,
    [UserID]             INT              NOT NULL,
    [IsMailSent]         BIT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_Replica_EmailToCandidateTemp_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

