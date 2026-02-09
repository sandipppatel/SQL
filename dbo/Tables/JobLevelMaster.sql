CREATE TABLE [dbo].[JobLevelMaster] (
    [JobLevelID]          INT              IDENTITY (1, 1) NOT NULL,
    [JobLevelName]        VARCHAR (100)    NOT NULL,
    [JobLevelDescription] NVARCHAR (1000)  NOT NULL,
    [IsActive]            BIT              CONSTRAINT [DF_JobLevelMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_JobLevelMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [ModifiedDate]        DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobLevelMaster] PRIMARY KEY CLUSTERED ([JobLevelID] ASC) WITH (FILLFACTOR = 90)
);


GO

