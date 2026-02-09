CREATE TABLE [dbo].[CaseManagementRequest] (
    [RequestID]      INT            IDENTITY (1, 1) NOT NULL,
    [RequestTypeID]  INT            NOT NULL,
    [EntityID]       INT            NOT NULL,
    [PriorityID]     INT            NOT NULL,
    [StatusID]       INT            NOT NULL,
    [CreatedBy]      INT            NOT NULL,
    [CreatedOn]      DATETIME       NOT NULL,
    [UpdatedBy]      INT            NULL,
    [UpdatedOn]      DATETIME       NULL,
    [OwnerShipID]    INT            NULL,
    [CC]             NVARCHAR (100) NULL,
    [DueDate]        DATETIME       NULL,
    [CandidateID]    INT            NULL,
    [AssignedTo]     VARCHAR (MAX)  NULL,
    [AcceptedBy]     INT            NULL,
    [AcceptedOn]     DATETIME       NULL,
    [CandidateName]  NVARCHAR (250) NULL,
    [CreatedByName]  NVARCHAR (100) NULL,
    [OwnerShipName]  NVARCHAR (100) NULL,
    [AssignedToName] NVARCHAR (MAX) NULL,
    [UpdateByName]   NVARCHAR (100) NULL,
    [RejectedBy]     INT            NULL,
    [RejectedOn]     DATETIME       NULL,
    [RequestFrom]    VARCHAR (100)  NULL,
    [CompanyID]      INT            NULL,
    CONSTRAINT [PK_CaseManagementRequest] PRIMARY KEY CLUSTERED ([RequestID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_Request_MasterList] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_Request_MasterList1] FOREIGN KEY ([PriorityID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_Request_MasterList2] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_Request_RequestType] FOREIGN KEY ([RequestTypeID]) REFERENCES [dbo].[CaseManagementRequestType] ([RequestTypeID])
);


GO

