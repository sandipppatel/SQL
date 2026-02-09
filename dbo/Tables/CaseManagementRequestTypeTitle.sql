CREATE TABLE [dbo].[CaseManagementRequestTypeTitle] (
    [RequestTypeTitleID] INT            IDENTITY (1, 1) NOT NULL,
    [RequestTypeID]      INT            NOT NULL,
    [Name]               NVARCHAR (100) NULL,
    [CreatedBy]          INT            NOT NULL,
    [CreatedOn]          DATETIME       CONSTRAINT [DF_RequestTypeTitle_CreatedOn] DEFAULT (getdate()) NOT NULL,
    [IsActive]           BIT            CONSTRAINT [DF_RequestTypeTitle_IsActive] DEFAULT ((0)) NOT NULL,
    [AccessByRoles]      VARCHAR (MAX)  NULL,
    [SortOrder]          INT            CONSTRAINT [DF__RequestTy__SortO__093F5D4E] DEFAULT ((0)) NOT NULL,
    [UpdatedBy]          INT            NULL,
    [UpdatedOn]          DATETIME       NULL,
    [ClientID]           INT            CONSTRAINT [DF_CaseManagementRequestTypeTitle_ClientID] DEFAULT ((0)) NOT NULL,
    [CompanyID]          INT            NULL,
    CONSTRAINT [PK_CaseManagementRequestTypeTitle] PRIMARY KEY CLUSTERED ([RequestTypeTitleID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequestTypeTitle_RequestType] FOREIGN KEY ([RequestTypeID]) REFERENCES [dbo].[CaseManagementRequestType] ([RequestTypeID]),
    CONSTRAINT [IX_RequestTypeID_Name] UNIQUE NONCLUSTERED ([RequestTypeID] ASC, [Name] ASC) WITH (FILLFACTOR = 90)
);


GO

