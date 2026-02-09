CREATE TABLE [dbo].[VeteranUserCareerInterest] (
    [VeteranUserCareerInterestID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                               INT              NOT NULL,
    [MinCompensation]                      MONEY            NULL,
    [IsFindEmployment]                     BIT              NULL,
    [IsNotWillingToMove]                   BIT              NULL,
    [DistanceWillingToCommute]             NUMERIC (5, 2)   NULL,
    [TimeWillingToCommute]                 VARCHAR (50)     NULL,
    [IsPriorProfileCreated]                BIT              NULL,
    [MethodToBegunSearch]                  VARCHAR (500)    NULL,
    [IsAnyOfferYouHad]                     BIT              NULL,
    [IsAnyOfTheseOfferAccepted]            BIT              NULL,
    [ReasonForNotAcceptedOffer]            VARCHAR (500)    NULL,
    [GreatestStrengths]                    VARCHAR (500)    NULL,
    [GreatestWeaknesses]                   VARCHAR (500)    NULL,
    [ExampleOfStrengthsDemonstrated]       VARCHAR (4000)   NULL,
    [ProfessionalAchievements]             VARCHAR (500)    NULL,
    [QualitiesAndCharacteristicOfEmployer] VARCHAR (1500)   NULL,
    [TranslateToCivilianEmployment]        VARCHAR (1500)   NULL,
    [LongTermCareerGoals]                  VARCHAR (500)    NULL,
    [CreatedBy]                            INT              NULL,
    [CreatedDate]                          DATETIME         CONSTRAINT [DF_VeteranUserCareerInterest_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserCareerInterest] PRIMARY KEY CLUSTERED ([VeteranUserCareerInterestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

