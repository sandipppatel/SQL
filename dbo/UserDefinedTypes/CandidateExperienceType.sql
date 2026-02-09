CREATE TYPE [dbo].[CandidateExperienceType] AS TABLE (
    [ID]                     INT            IDENTITY (1, 1) NOT NULL,
    [JobTitle]               VARCHAR (500)  NULL,
    [CompanyName]            VARCHAR (250)  NULL,
    [Industry]               VARCHAR (250)  NULL,
    [DatesofEmployment]      VARCHAR (250)  NULL,
    [StartDate]              DATETIME       NULL,
    [EndDate]                DATETIME       NULL,
    [Experience]             DECIMAL (5, 2) NULL,
    [LocationofEmployment]   VARCHAR (500)  NULL,
    [SkillUsed]              VARCHAR (MAX)  NULL,
    [Responsibilities]       VARCHAR (500)  NULL,
    [IsCurrentlyWorkingHere] BIT            NULL,
    [CandidateID]            INT            NULL);


GO

