CREATE TABLE [dbo].[CandidateConnectMaster] (
    [CombinationID]      INT              IDENTITY (1, 1) NOT NULL,
    [CandidateGroup]     VARCHAR (50)     NOT NULL,
    [CandidateGroupName] VARCHAR (100)    NOT NULL,
    [CallPurpose]        VARCHAR (50)     NOT NULL,
    [CallPurposeName]    VARCHAR (200)    NOT NULL,
    [CompanyID]          INT              CONSTRAINT [DF_CandidateConnectMaster_CompanyID] DEFAULT ((1)) NULL,
    [IsActive]           BIT              CONSTRAINT [DF_CandidateConnectMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_CandidateConnectMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]          INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateConnectMaster] PRIMARY KEY CLUSTERED ([CombinationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

