CREATE TABLE [dbo].[ClientArtieConfiguration] (
    [ClientArtieConfigurationID] INT           IDENTITY (1, 1) NOT NULL,
    [ClientID]                   INT           NOT NULL,
    [TechnicalSkills]            INT           NULL,
    [MustHaveSkills]             INT           NULL,
    [NicetoHaveSkills]           INT           NULL,
    [SoftSkills]                 INT           NULL,
    [IndustryMatch]              INT           NULL,
    [JobTitleMatch]              INT           NULL,
    [Certification]              INT           NULL,
    [Domain]                     INT           NULL,
    [EducationDegree]            INT           NULL,
    [EducationSemantic]          INT           NULL,
    [Company]                    INT           NULL,
    [IsActive]                   BIT           DEFAULT ((1)) NOT NULL,
    [CreatedBy]                  VARCHAR (100) NULL,
    [CreatedDate]                DATETIME      DEFAULT (getdate()) NULL,
    [UpdatedBy]                  VARCHAR (100) NULL,
    [UpdatedDate]                DATETIME      NULL,
    PRIMARY KEY CLUSTERED ([ClientArtieConfigurationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientArtieConfiguration_Client] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

