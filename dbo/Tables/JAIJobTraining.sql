CREATE TABLE [dbo].[JAIJobTraining] (
    [JAIJobTrainingID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementJobDescription] VARCHAR (MAX)    NULL,
    [JobTitleText]              VARCHAR (255)    NULL,
    [CityName]                  VARCHAR (20)     NULL,
    [StateName]                 VARCHAR (20)     NULL,
    [Zipcode]                   VARCHAR (20)     NULL,
    [ManualJAIScore]            DECIMAL (5, 2)   NULL,
    [SAScore]                   DECIMAL (5, 2)   NULL,
    [JobSkills]                 VARCHAR (MAX)    NULL,
    [CreatedDate]               DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JAIJobTraining] PRIMARY KEY CLUSTERED ([JAIJobTrainingID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

