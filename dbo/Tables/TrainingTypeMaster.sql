CREATE TABLE [dbo].[TrainingTypeMaster] (
    [TrainingTypeMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [TrainingType]         VARCHAR (100)    NOT NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_TrainingTypeMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]         DATETIME         NULL,
    [CreatedBy]            INT              NOT NULL,
    [ModifiedBy]           INT              NULL,
    [IsActive]             BIT              CONSTRAINT [DF_TrainingTypeMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CompanyID]            INT              DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TrainingTypeMaster] PRIMARY KEY CLUSTERED ([TrainingTypeMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

