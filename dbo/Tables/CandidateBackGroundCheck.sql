CREATE TABLE [dbo].[CandidateBackGroundCheck] (
    [CandidateBackGroundCheckID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]                INT              NOT NULL,
    [BackGroundCheckDocument]    VARBINARY (MAX)  NOT NULL,
    [FileName]                   VARCHAR (300)    NOT NULL,
    [FileExtension]              VARCHAR (10)     NOT NULL,
    [FileType]                   VARCHAR (255)    NOT NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [ProspectiveID]              INT              NOT NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_CandidateBackGroundCheck_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateBackGroundCheck] PRIMARY KEY CLUSTERED ([CandidateBackGroundCheckID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateBackGroundCheck_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateBackGroundCheck_ProspectiveMaster] FOREIGN KEY ([ProspectiveID]) REFERENCES [dbo].[ProspectiveMaster] ([ProspectiveID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateBackGroundCheck_ProspectiveID]
    ON [dbo].[CandidateBackGroundCheck]([ProspectiveID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

