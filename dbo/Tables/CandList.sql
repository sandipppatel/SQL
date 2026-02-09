CREATE TABLE [dbo].[CandList] (
    [srno]        BIGINT           NULL,
    [CandidateID] INT              NOT NULL,
    [email]       VARCHAR (255)    NULL,
    [firstName]   VARCHAR (50)     NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO

