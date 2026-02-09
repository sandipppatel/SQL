CREATE TYPE [dbo].[Beta_RchilliDetailsType] AS TABLE (
    [CandidateID]          INT           NOT NULL,
    [RchilliDetailsTxnID]  INT           NOT NULL,
    [RchilliDetailsTypeID] INT           NULL,
    [RchilliDetailsText]   VARCHAR (MAX) NULL);


GO

