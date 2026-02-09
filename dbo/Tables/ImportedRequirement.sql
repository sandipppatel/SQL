CREATE TABLE [dbo].[ImportedRequirement] (
    [ImportedRequirementID]      INT              IDENTITY (1, 1) NOT NULL,
    [ImportedRequirementsFileID] INT              NOT NULL,
    [ClientID]                   INT              NOT NULL,
    [RequirementCode]            VARCHAR (20)     NOT NULL,
    [JobTitleID]                 INT              NOT NULL,
    [JobDescription]             NVARCHAR (MAX)   NOT NULL,
    [MSPOwner]                   VARCHAR (100)    NULL,
    [StartDate]                  DATETIME         NOT NULL,
    [CityID]                     INT              NULL,
    [StateID]                    INT              NULL,
    [ClientHiringManagerID]      INT              NULL,
    [JobClass]                   VARCHAR (20)     NULL,
    [JobStatus]                  VARCHAR (20)     NULL,
    [RequestType]                VARCHAR (20)     NULL,
    [IsRemote]                   BIT              NOT NULL,
    [Comments]                   VARCHAR (500)    NULL,
    [Released]                   VARCHAR (100)    NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [CreatedBy]                  INT              NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [ModifiedBy]                 INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKImportedRequirement] PRIMARY KEY CLUSTERED ([ImportedRequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ImportedRequirement_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_ImportedRequirement_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ImportedRequirement_ImportedRequirementsFile] FOREIGN KEY ([ImportedRequirementsFileID]) REFERENCES [dbo].[ImportedRequirementsFile] ([ImportedRequirementsFileID]),
    CONSTRAINT [FK_ImportedRequirement_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID])
);


GO

