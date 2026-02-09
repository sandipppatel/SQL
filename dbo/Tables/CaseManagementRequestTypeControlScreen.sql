CREATE TABLE [dbo].[CaseManagementRequestTypeControlScreen] (
    [RequestTypeControlScreenID] INT          IDENTITY (1, 1) NOT NULL,
    [RequestTypeID]              INT          NOT NULL,
    [RequestTypeControlID]       INT          NOT NULL,
    [RoleID]                     INT          NULL,
    [ScreenName]                 VARCHAR (20) NOT NULL,
    [RenderType]                 CHAR (1)     NOT NULL,
    [CreatedBy]                  INT          NOT NULL,
    [CreatedOn]                  DATETIME     NOT NULL,
    [UpdatedBy]                  INT          NULL,
    [UpdatedOn]                  DATETIME     NULL,
    CONSTRAINT [PK_CaseManagementRequestTypeControlScreen] PRIMARY KEY CLUSTERED ([RequestTypeControlScreenID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequestTypeControlScreen_RequestType] FOREIGN KEY ([RequestTypeID]) REFERENCES [dbo].[CaseManagementRequestType] ([RequestTypeID]),
    CONSTRAINT [FK_RequestTypeControlScreen_RequestTypeControl] FOREIGN KEY ([RequestTypeControlID]) REFERENCES [dbo].[CaseManagementRequestTypeControl] ([RequestTypeControlID]),
    CONSTRAINT [FK_RequestTypeControlScreen_Role] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[CaseManagementRole] ([RoleID])
);


GO

