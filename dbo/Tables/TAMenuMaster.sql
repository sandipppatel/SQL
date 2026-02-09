CREATE TABLE [dbo].[TAMenuMaster] (
    [MenuID]       INT              NOT NULL,
    [ParentID]     INT              NULL,
    [MenuTitle]    VARCHAR (80)     NULL,
    [Description]  VARCHAR (250)    NULL,
    [ResourceKey]  VARCHAR (250)    NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [ModifiedDate] DATETIME         NULL,
    [IsActive]     BIT              NOT NULL
);


GO

