CREATE TABLE [dbo].[RequestDetail] (
    [RequestDetailID]       INT              IDENTITY (1, 1) NOT NULL,
    [OnboardingCheckListID] INT              NOT NULL,
    [Key]                   INT              NOT NULL,
    [Value]                 NVARCHAR (MAX)   NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedOn]             DATETIME         NOT NULL,
    [UpdatedBy]             INT              NULL,
    [UpdatedOn]             DATETIME         NULL,
    [OfferAcceptedID]       INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [RequestID]             INT              NULL,
    CONSTRAINT [PK_RequestDetail] PRIMARY KEY CLUSTERED ([RequestDetailID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequestDetail_OnboardingCheckList] FOREIGN KEY ([OnboardingCheckListID]) REFERENCES [dbo].[OnboardingCheckList] ([OnboardingCheckListID])
);


GO

