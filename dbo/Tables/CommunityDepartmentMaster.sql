CREATE TABLE [dbo].[CommunityDepartmentMaster] (
    [CommunityDepartmentID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityDepartmentName] VARCHAR (150)    NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityDepartmentMaster] PRIMARY KEY CLUSTERED ([CommunityDepartmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

