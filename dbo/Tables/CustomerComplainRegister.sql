CREATE TABLE [dbo].[CustomerComplainRegister] (
    [CustomerComplainRegisterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                   INT              NOT NULL,
    [Complain]                   VARCHAR (MAX)    NOT NULL,
    [ComplainDate]               DATETIME         NOT NULL,
    [CreatedBy]                  INT              NOT NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_CustomerComplainRegister_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [IsActive]                   BIT              CONSTRAINT [DF_CustomerComplainRegister_IsActive] DEFAULT ((1)) NULL,
    [DepartmentType]             INT              NULL,
    [CategoryType]               INT              NULL,
    [ValueType]                  INT              NULL,
    [ProbabilityType]            INT              NULL,
    [ImpactType]                 INT              NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_CustomerComplainRegister_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [DepartmentID]               INT              NULL,
    [RiskStatusID]               INT              NULL,
    [ClientGeneralDocumentID]    INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CustomerComplainRegister] PRIMARY KEY CLUSTERED ([CustomerComplainRegisterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CustomerComplainRegister_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_CustomerComplainRegister_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE FULLTEXT INDEX ON [dbo].[CustomerComplainRegister]
    ([Complain] LANGUAGE 1033)
    KEY INDEX [PK_CustomerComplainRegister]
    ON [ClientMasterCatalog];


GO

