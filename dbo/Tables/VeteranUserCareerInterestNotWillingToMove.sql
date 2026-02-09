CREATE TABLE [dbo].[VeteranUserCareerInterestNotWillingToMove] (
    [VeteranUserCareerInterestNotWillingToMoveID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserCareerInterestID]                 INT              NOT NULL,
    [CityID]                                      INT              NULL,
    [StateID]                                     INT              NULL,
    [LinkID]                                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserCareerInterestDoNotMoveAnyCountry] PRIMARY KEY CLUSTERED ([VeteranUserCareerInterestNotWillingToMoveID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserCareerInterestDoNotMoveAnyCountry_CityMaster] FOREIGN KEY ([CityID]) REFERENCES [dbo].[CityMaster] ([CityID]),
    CONSTRAINT [FK_VeteranUserCareerInterestDoNotMoveAnyCountry_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [FK_VeteranUserCareerInterestDoNotMoveAnyCountry_VeteranUserCareerInterest] FOREIGN KEY ([VeteranUserCareerInterestID]) REFERENCES [dbo].[VeteranUserCareerInterest] ([VeteranUserCareerInterestID])
);


GO

