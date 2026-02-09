CREATE TABLE [dbo].[SupportProviderCandidateUpload] (
    [FileID]                     INT              IDENTITY (1, 1) NOT NULL,
    [BucketFileID]               VARCHAR (50)     NULL,
    [IsRestrictedToOrganization] BIT              NULL,
    [IsRangamDirectContact]      BIT              NULL,
    [CompanyID]                  INT              NULL,
    [StatusID]                   INT              NULL,
    [FileName]                   VARCHAR (100)    NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NULL,
    [FileStatus]                 VARCHAR (50)     NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    [SupportProviderID]          INT              NULL,
    PRIMARY KEY CLUSTERED ([FileID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SupportProviderCandidateUpload_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]),
    CONSTRAINT [FK_SupportProviderCandidateUpload_SupportProviderMaster] FOREIGN KEY ([SupportProviderID]) REFERENCES [dbo].[SupportProviderMaster] ([SupportProviderID]),
    CONSTRAINT [FK_SupportProviderCandidateUpload_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

