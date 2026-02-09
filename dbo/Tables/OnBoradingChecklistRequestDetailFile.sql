CREATE TABLE [dbo].[OnBoradingChecklistRequestDetailFile] (
    [OnBoradingChecklistRequestDetailFileID] INT              IDENTITY (1, 1) NOT NULL,
    [OnboardingChecklistRequestDetailID]     INT              NOT NULL,
    [File]                                   VARBINARY (MAX)  NOT NULL,
    [FileName]                               VARCHAR (255)    NOT NULL,
    [UploadDate]                             DATETIME         NOT NULL,
    [UploadedBy]                             INT              NOT NULL,
    [CompanyID]                              TINYINT          NOT NULL,
    [LinkID]                                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnBoradingChecklistRequestDetailFile] PRIMARY KEY CLUSTERED ([OnBoradingChecklistRequestDetailFileID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OnBoradingChecklistRequestDetailFile_OnboardingChecklistRequestDetail] FOREIGN KEY ([OnboardingChecklistRequestDetailID]) REFERENCES [dbo].[OnboardingChecklistRequestDetail] ([OnboardingChecklistRequestDetailID])
);


GO

