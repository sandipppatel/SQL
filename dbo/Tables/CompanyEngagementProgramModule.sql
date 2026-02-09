CREATE TABLE [dbo].[CompanyEngagementProgramModule] (
    [CompanyEngagementProgramModuleID] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyEngagementProgramID]       INT              NOT NULL,
    [EngagementModuleID]               INT              NOT NULL,
    [IsActive]                         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                        INT              NOT NULL,
    [CreatedDate]                      DATETIME         NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyEngagementProgramModule] PRIMARY KEY CLUSTERED ([CompanyEngagementProgramModuleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CompanyEngagementProgramModule_EngagementModule1] FOREIGN KEY ([EngagementModuleID]) REFERENCES [dbo].[EngagementModule] ([EngagementModuleID])
);


GO

