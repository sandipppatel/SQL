CREATE TYPE [dbo].[VeteranUserCareerInterestRightPositionType] AS TABLE (
    [VeteranUserCareerInterestRightPositionID] INT            NULL,
    [ConsiderJobOutsideTarget]                 BIT            NULL,
    [RemainPresentArea]                        VARCHAR (1500) NULL,
    [WillingWorkOnNonSchedule]                 BIT            NULL,
    [TypeWorkScheduleLookingfor]               VARCHAR (500)  NULL,
    [WillingToTravel]                          BIT            NULL,
    [TravelDetail]                             VARCHAR (500)  NULL,
    [OpposedToTravelDetail]                    VARCHAR (500)  NULL,
    [WhenAvailableToBeginWork]                 VARCHAR (500)  NULL,
    [WhatPositionLikeToFind]                   VARCHAR (500)  NULL,
    [FeelOnPosition]                           VARCHAR (1500) NULL);


GO

