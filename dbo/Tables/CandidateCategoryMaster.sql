CREATE TABLE [dbo].[CandidateCategoryMaster] (
    [CandidateCategoryMasterID]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateCategoryName]        VARCHAR (100)    NOT NULL,
    [CandidateCategoryDescription] NVARCHAR (1000)  NOT NULL,
    [IsActive]                     BIT              CONSTRAINT [DF_CandidateCategoryMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]                  DATETIME         CONSTRAINT [DF_CandidateCategoryMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                    INT              NOT NULL,
    [ModifiedDate]                 DATETIME         NULL,
    [ModifiedBy]                   INT              NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCategoryMaster] PRIMARY KEY CLUSTERED ([CandidateCategoryMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

