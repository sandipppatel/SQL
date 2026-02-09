CREATE TABLE [dbo].[MetropolitanAreaMaster] (
    [MetropolitanAreaID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]               VARCHAR (100)    NOT NULL,
    [FIPSCode]           INT              NULL,
    [IsActive]           BIT              CONSTRAINT [DF__Metropoli__IsAct__24EAD6E9] DEFAULT ((1)) NULL,
    [CBSACode]           FLOAT (53)       NULL,
    [Population]         FLOAT (53)       NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MetropolitanArea] PRIMARY KEY CLUSTERED ([MetropolitanAreaID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

