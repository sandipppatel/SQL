CREATE TABLE [dbo].[CaseManagementRequestType] (
    [RequestTypeID] INT            IDENTITY (1, 1) NOT NULL,
    [EntityID]      INT            NOT NULL,
    [Name]          NVARCHAR (100) NOT NULL,
    [IsActive]      BIT            CONSTRAINT [DF_RequestType_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]     INT            NOT NULL,
    [CreatedOn]     DATETIME       CONSTRAINT [DF_RequestType_CreatedOn] DEFAULT (getdate()) NOT NULL,
    [AccessByRoles] VARCHAR (MAX)  NOT NULL,
    [UpdatedBy]     INT            NULL,
    [UpdatedOn]     DATETIME       NULL,
    [AssignedTo]    VARCHAR (MAX)  NULL,
    [ClientID]      INT            DEFAULT ((0)) NOT NULL,
    [CompanyID]     INT            NULL,
    CONSTRAINT [PK_CaseManagementRequestType] PRIMARY KEY CLUSTERED ([RequestTypeID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestType_MasterList] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [IX_RequestType] UNIQUE NONCLUSTERED ([EntityID] ASC, [Name] ASC) WITH (FILLFACTOR = 90)
);


GO

