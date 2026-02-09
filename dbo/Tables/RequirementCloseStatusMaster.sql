CREATE TABLE [dbo].[RequirementCloseStatusMaster] (
    [RequirementCloseStatusID] INT              IDENTITY (1, 1) NOT NULL,
    [CloseStatusName]          VARCHAR (50)     NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_RequirementCloseStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementCloseStatusMaster] PRIMARY KEY CLUSTERED ([RequirementCloseStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

