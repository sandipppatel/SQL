CREATE TABLE [dbo].[VeteranUserCareerInterestRightPosition] (
    [VeteranUserCareerInterestRightPositionID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserCareerInterestID]              INT              NOT NULL,
    [IsJobOutsideOfTargetAreaPreferrable]      BIT              NULL,
    [ReasonToRemainInPresentArea]              VARCHAR (1500)   NULL,
    [IsWillingToWorkOnNonSchedule]             BIT              NULL,
    [TypeOfWorkSchedule]                       VARCHAR (500)    NULL,
    [IsWillingToTravel]                        BIT              NULL,
    [FrequencyForTravel]                       VARCHAR (500)    NULL,
    [ReasonForOpposedToTravel]                 VARCHAR (500)    NULL,
    [WhenAvailableToBeginWork]                 VARCHAR (500)    NULL,
    [TypeOfEmploymentWillingToFind]            VARCHAR (4000)   NULL,
    [OrderToAttainThisEmployment]              VARCHAR (4000)   NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserCareerInterestRightPosition] PRIMARY KEY CLUSTERED ([VeteranUserCareerInterestRightPositionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserCareerInterestRightPosition_VeteranUserCareerInterest] FOREIGN KEY ([VeteranUserCareerInterestID]) REFERENCES [dbo].[VeteranUserCareerInterest] ([VeteranUserCareerInterestID])
);


GO

