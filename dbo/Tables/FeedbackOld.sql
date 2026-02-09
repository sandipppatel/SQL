CREATE TABLE [dbo].[FeedbackOld] (
    [FeedBackID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]        INT              NOT NULL,
    [TrackDateTime] DATETIME         NOT NULL,
    [Comment]       VARCHAR (MAX)    NULL,
    [FileName]      VARCHAR (300)    NULL,
    [FileType]      VARCHAR (255)    NULL,
    [FileExtension] VARCHAR (10)     NULL,
    [FileContent]   VARBINARY (MAX)  NULL,
    [Status]        INT              NULL,
    [Reply]         VARCHAR (MAX)    NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_FeedbackOld_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackOld] PRIMARY KEY CLUSTERED ([FeedBackID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

