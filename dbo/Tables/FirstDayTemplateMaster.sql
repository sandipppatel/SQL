CREATE TABLE [dbo].[FirstDayTemplateMaster] (
    [FirstDayTemplateID]   INT              IDENTITY (1, 1) NOT NULL,
    [FirstDayTemplateName] VARCHAR (512)    NOT NULL,
    [CommunityClientID]    INT              NULL,
    [CommunityMemberID]    INT              NULL,
    [CreatedDate]          DATETIME         NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [IsActive]             BIT              CONSTRAINT [DF_FirstDayTemplateMaster_IsActive] DEFAULT ((1)) NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FirstDayTemplateMaster] PRIMARY KEY CLUSTERED ([FirstDayTemplateID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_FirstDayTemplateMaster_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_FirstDayTemplateMaster_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_FirstDayTemplateMaster_CommunityMemberMaster1] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

