CREATE TABLE [dbo].[ReferralJobBoardMaster] (
    [ReferralJobBoardMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                     NVARCHAR (500)   NOT NULL,
    [IsActive]                 BIT              CONSTRAINT [DF_ReferralJobBoardMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReferralJobBoardMaster] PRIMARY KEY CLUSTERED ([ReferralJobBoardMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

