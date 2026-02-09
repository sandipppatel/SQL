CREATE TABLE [dbo].[RchilliDetailsMaster] (
    [RchilliDetailsMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [RchilliJsonData]        VARCHAR (MAX)    NULL,
    [CandidateID]            INT              NOT NULL,
    [SelectionID]            INT              NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [UserID]                 INT              NOT NULL,
    [ParsedFrom]             INT              NULL,
    [CompanyID]              TINYINT          NOT NULL,
    [ProfileUsedClick]       INT              DEFAULT ((1)) NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL
);


GO

CREATE NONCLUSTERED INDEX [IX_RchilliDetailsMaster_SelectionID]
    ON [dbo].[RchilliDetailsMaster]([SelectionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID_CompanyID]
    ON [dbo].[RchilliDetailsMaster]([CandidateID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

