CREATE TABLE [dbo].[CommunityAppVerification] (
    [CommunityAppVerificationId] INT              IDENTITY (1, 1) NOT NULL,
    [EmailCode]                  VARCHAR (10)     NOT NULL,
    [CommunityMemberId]          INT              NOT NULL,
    [IsVerify]                   BIT              CONSTRAINT [DF_CommunityAppVerification_IsVerify] DEFAULT ((0)) NOT NULL,
    [VerificationDate]           DATETIME         NULL,
    [EntryDate]                  DATETIME         CONSTRAINT [DF_CommunityAppVerification_EntryDate] DEFAULT (dateadd(hour,(48),getdate())) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    [IsAgreeTermAndPrivacy]      BIT              NULL,
    CONSTRAINT [PK_CommunityAppVerification] PRIMARY KEY CLUSTERED ([CommunityAppVerificationId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityAppVerification_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberId]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

