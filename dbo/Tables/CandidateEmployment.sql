CREATE TABLE [dbo].[CandidateEmployment] (
    [CandidateEmployementID]   INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [IsCurrentEmployed]        BIT              NOT NULL,
    [IsEmployedin12Months]     BIT              NOT NULL,
    [havePriorExperience]      BIT              NOT NULL,
    [WillingToRelocate]        TINYINT          NOT NULL,
    [DoHopeToEnterNewField]    BIT              NOT NULL,
    [WhyDoHopeToEnterNewField] VARCHAR (100)    NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEmployement] PRIMARY KEY CLUSTERED ([CandidateEmployementID] ASC) WITH (FILLFACTOR = 90)
);


GO

