CREATE TABLE [dbo].[CaseManagementRole] (
    [RoleID]    INT           IDENTITY (1, 1) NOT NULL,
    [Name]      VARCHAR (100) NOT NULL,
    [IsActive]  BIT           NOT NULL,
    [CreatedBy] INT           NOT NULL,
    [CreatedOn] DATETIME      NOT NULL,
    [ClientID]  INT           DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_CaseManagementRole] PRIMARY KEY CLUSTERED ([RoleID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [IX_Role] UNIQUE NONCLUSTERED ([Name] ASC, [ClientID] ASC) WITH (FILLFACTOR = 90)
);


GO

