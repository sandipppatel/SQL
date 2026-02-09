CREATE TABLE [dbo].[CompanyEngagementModuleEntry] (
    [CompanyEngagementModuleEntryID]   INT              IDENTITY (1, 1) NOT NULL,
    [CompanyEngagementProgramModuleID] INT              NOT NULL,
    [EngagementModuleEntryID]          INT              NOT NULL,
    [IsRequired]                       BIT              DEFAULT ((0)) NOT NULL,
    [FillRow]                          BIT              DEFAULT ((0)) NOT NULL,
    [RowNumber]                        INT              NOT NULL,
    [OrderInRow]                       INT              NOT NULL,
    [IsActive]                         BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]                        INT              NOT NULL,
    [CreatedDate]                      DATETIME         NOT NULL,
    [ModifiedBy]                       INT              NULL,
    [ModifiedDate]                     DATETIME         NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyEngagementModuleEntry] PRIMARY KEY CLUSTERED ([CompanyEngagementModuleEntryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

