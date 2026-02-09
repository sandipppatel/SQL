CREATE TABLE [dbo].[CandidateRchilliDetailsTypeMaster] (
    [CandidateRchilliDetailsTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CandidateRchilliDetailsTypeText] VARCHAR (250)    NOT NULL,
    [CompanyID]                       TINYINT          NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RchilliDetailsMasterType] PRIMARY KEY CLUSTERED ([CandidateRchilliDetailsTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

