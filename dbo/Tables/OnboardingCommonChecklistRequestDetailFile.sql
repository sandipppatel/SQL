CREATE TABLE [dbo].[OnboardingCommonChecklistRequestDetailFile] (
    [OnboardingCommonChecklistRequestDetailFileID] INT              IDENTITY (1, 1) NOT NULL,
    [OnboardingCommonChecklistRequestDetailID]     INT              NOT NULL,
    [File]                                         VARBINARY (MAX)  NOT NULL,
    [FileName]                                     VARCHAR (255)    NOT NULL,
    [UploadDate]                                   DATETIME         NOT NULL,
    [UploadedBy]                                   INT              NOT NULL,
    [CompanyID]                                    TINYINT          NOT NULL,
    [LinkID]                                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardingCommonChecklistRequestDetailFile] PRIMARY KEY CLUSTERED ([OnboardingCommonChecklistRequestDetailFileID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OnboardingCommonChecklistRequestDetail_OnboardingCommonChecklistRequestDetail] FOREIGN KEY ([OnboardingCommonChecklistRequestDetailID]) REFERENCES [dbo].[OnboardingCommonChecklistRequestDetail] ([OnboardingCommonChecklistRequestDetailID])
);


GO

