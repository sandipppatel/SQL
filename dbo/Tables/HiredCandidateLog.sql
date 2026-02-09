CREATE TABLE [dbo].[HiredCandidateLog] (
    [CandidateID]         INT              NULL,
    [Birthdate]           VARCHAR (100)    NULL,
    [Address1]            VARCHAR (200)    NULL,
    [Address2]            VARCHAR (200)    NULL,
    [Zipcode]             VARCHAR (50)     NULL,
    [DegreeName]          VARCHAR (255)    NULL,
    [InstitutionName]     VARCHAR (255)    NULL,
    [EducationDetails]    VARCHAR (MAX)    NULL,
    [PassingYear]         SMALLINT         NULL,
    [IsGraduate]          BIT              NULL,
    [Major]               VARCHAR (50)     NULL,
    [Minor]               VARCHAR (50)     NULL,
    [EduAddress1]         VARCHAR (200)    NULL,
    [ZIPCodeID]           INT              NULL,
    [VisaID]              INT              NULL,
    [VisaNote]            VARCHAR (500)    NULL,
    [VisaExpiryDate]      VARCHAR (100)    NULL,
    [FromTab]             VARCHAR (100)    NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         DEFAULT (getdate()) NOT NULL,
    [HiredCandidateLogID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([HiredCandidateLogID] ASC) WITH (FILLFACTOR = 90)
);


GO

