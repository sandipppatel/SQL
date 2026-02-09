CREATE TABLE [dbo].[InterviewDressCode] (
    [DressCodeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DressCode]   VARCHAR (100)    NULL,
    [InterviewID] INT              NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_InterviewDressCode_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DressCodeID] PRIMARY KEY CLUSTERED ([DressCodeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewDressCode_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

