CREATE TABLE [dbo].[CaseManagementRequestTypeControl] (
    [RequestTypeControlID]      INT            IDENTITY (1, 1) NOT NULL,
    [RequestTypeTitleID]        INT            NOT NULL,
    [Label]                     NVARCHAR (MAX) NOT NULL,
    [Type]                      VARCHAR (50)   NULL,
    [IsRequired]                BIT            NOT NULL,
    [DefaultValue]              NVARCHAR (100) NULL,
    [DataKey]                   NVARCHAR (100) NULL,
    [IsActive]                  BIT            NOT NULL,
    [AccessByRoles]             VARCHAR (MAX)  NULL,
    [ControlValidationRuleID]   SMALLINT       NULL,
    [CreatedBy]                 INT            NOT NULL,
    [CreatedOn]                 DATETIME       NOT NULL,
    [UpdatedBy]                 INT            NULL,
    [UpdatedOn]                 DATETIME       NULL,
    [Tooltip]                   NVARCHAR (MAX) NULL,
    [MinLength]                 SMALLINT       NULL,
    [MaxLength]                 SMALLINT       NULL,
    [SortOrder]                 SMALLINT       NULL,
    [ClientID]                  INT            CONSTRAINT [DF_CaseManagementRequestTypeControl_ClientID] DEFAULT ((0)) NOT NULL,
    [IsDisplay]                 BIT            DEFAULT ((1)) NOT NULL,
    [IsRenderOnSingleRow]       BIT            DEFAULT ((0)) NOT NULL,
    [RequiredValidationMessage] NVARCHAR (500) NULL,
    CONSTRAINT [PK_CaseManagementRequestTypeControl] PRIMARY KEY CLUSTERED ([RequestTypeControlID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestTypeControl_RequestTypeTitle] FOREIGN KEY ([RequestTypeTitleID]) REFERENCES [dbo].[CaseManagementRequestTypeTitle] ([RequestTypeTitleID])
);


GO

