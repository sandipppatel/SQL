CREATE TABLE [dbo].[CandidateSSNDiscrepancy] (
    [DiscrepancyID] INT            IDENTITY (1, 1) NOT NULL,
    [CandidateID]   INT            NOT NULL,
    [PreviousSSN]   NVARCHAR (250) NULL,
    [NewSSN]        NVARCHAR (250) NULL,
    [EntryStage]    VARCHAR (50)   NOT NULL,
    [CreatedDate]   DATETIME       DEFAULT (getdate()) NULL,
    [CreatedBy]     INT            NOT NULL,
    [Status]        VARCHAR (50)   DEFAULT ('Pending') NULL,
    [SelectionID]   INT            DEFAULT ((0)) NULL,
    PRIMARY KEY CLUSTERED ([DiscrepancyID] ASC) WITH (FILLFACTOR = 90)
);


GO

