CREATE TABLE [dbo].[VeteranUserCareerInterestFindEmployment] (
    [VeteranUserCareerInterestFindEmploymentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserCareerInterestID]               INT              NOT NULL,
    [CityID]                                    INT              NULL,
    [StateID]                                   INT              NULL,
    [LinkID]                                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserCareerInterestJobRequireLocation] PRIMARY KEY CLUSTERED ([VeteranUserCareerInterestFindEmploymentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserCareerInterestJobRequireLocation_CityMaster] FOREIGN KEY ([CityID]) REFERENCES [dbo].[CityMaster] ([CityID]),
    CONSTRAINT [FK_VeteranUserCareerInterestJobRequireLocation_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [FK_VeteranUserCareerInterestJobRequireLocation_VeteranUserCareerInterest] FOREIGN KEY ([VeteranUserCareerInterestID]) REFERENCES [dbo].[VeteranUserCareerInterest] ([VeteranUserCareerInterestID])
);


GO

