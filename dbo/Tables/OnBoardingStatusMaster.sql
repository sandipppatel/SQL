CREATE TABLE [dbo].[OnBoardingStatusMaster] (
    [OnBoardingStatusID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OnBoardingStatusText] VARCHAR (15)     NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_OnBoardingStatusMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnBoardingStatusMaster] PRIMARY KEY CLUSTERED ([OnBoardingStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

