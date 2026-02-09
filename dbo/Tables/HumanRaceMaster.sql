CREATE TABLE [dbo].[HumanRaceMaster] (
    [HumanRaceID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [HumanRaceText] VARCHAR (100)    NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_HumanRaceMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HumanRaceMaster] PRIMARY KEY CLUSTERED ([HumanRaceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

