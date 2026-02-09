CREATE TABLE [dbo].[CivilianEducationMaster] (
    [CivilianEducationID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CivilianEducationName] VARCHAR (150)    NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_CivilianEducationMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CivilianEducationMaster] PRIMARY KEY CLUSTERED ([CivilianEducationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

