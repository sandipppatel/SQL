CREATE TABLE [dbo].[JobTitleKeyWord] (
    [JobTitleKeyWordID] INT              IDENTITY (1, 1) NOT NULL,
    [JobTitleID]        INT              NOT NULL,
    [KeyWordText]       VARCHAR (8000)   NOT NULL,
    [CompanyID]         TINYINT          NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobTitleKeyWord] PRIMARY KEY CLUSTERED ([JobTitleKeyWordID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobTitleKeyWord_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID])
);


GO

