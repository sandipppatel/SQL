CREATE TABLE [dbo].[CommunityMemberDepartment] (
    [CommunityMemberDepartmentID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]           INT              NOT NULL,
    [CommunityDepartmentID]       INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberDepartment] PRIMARY KEY CLUSTERED ([CommunityMemberDepartmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberDepartment_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

