CREATE TABLE [dbo].[RequirementSkillAPITxn] (
    [RequirementSkillAPITxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]            INT              NULL,
    [RequestSentOn]            DATETIME         NULL,
    [RequestReceivedOn]        DATETIME         NULL,
    [Response]                 VARCHAR (MAX)    NULL,
    [Request]                  VARCHAR (MAX)    NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         NULL,
    [ResponseCode]             VARCHAR (100)    NULL,
    [RecommendationType]       VARCHAR (100)    NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSkillAPITxn_1] PRIMARY KEY CLUSTERED ([RequirementSkillAPITxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

