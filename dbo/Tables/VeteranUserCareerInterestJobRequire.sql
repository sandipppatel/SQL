CREATE TABLE [dbo].[VeteranUserCareerInterestJobRequire] (
    [VeteranUserCareerInterestJobRequireID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserCareerInterestID]           INT              NOT NULL,
    [TypeOfPosition]                        VARCHAR (100)    NULL,
    [TypeOfIndustry]                        VARCHAR (150)    NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserCareerInterestJobRequire] PRIMARY KEY CLUSTERED ([VeteranUserCareerInterestJobRequireID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserCareerInterestJobRequire_VeteranUserCareerInterest] FOREIGN KEY ([VeteranUserCareerInterestID]) REFERENCES [dbo].[VeteranUserCareerInterest] ([VeteranUserCareerInterestID])
);


GO

