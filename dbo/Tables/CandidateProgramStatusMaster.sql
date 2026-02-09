CREATE TABLE [dbo].[CandidateProgramStatusMaster] (
    [CandidateProgramStatusMasterID] INT           IDENTITY (1, 1) NOT NULL,
    [StatusName]                     VARCHAR (100) NOT NULL,
    [SortOrder]                      INT           NOT NULL,
    [IsActive]                       BIT           CONSTRAINT [DF_CandidateProgramStatusMaster_IsActive] DEFAULT ((0)) NOT NULL,
    [CreatedDate]                    DATETIME      CONSTRAINT [DF_CandidateProgramStatusMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                      INT           NOT NULL,
    [UpdatedDate]                    DATETIME      NULL,
    [UpdatedBy]                      INT           NULL,
    CONSTRAINT [PK_CandidateProgramStatusMaster] PRIMARY KEY CLUSTERED ([CandidateProgramStatusMasterID] ASC)
);


GO

