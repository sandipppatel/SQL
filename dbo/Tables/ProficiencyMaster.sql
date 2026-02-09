CREATE TABLE [dbo].[ProficiencyMaster] (
    [ProficiencyID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ProficiencyName] VARCHAR (50)     NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_ProficiencyMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProficiencyMaster] PRIMARY KEY CLUSTERED ([ProficiencyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

