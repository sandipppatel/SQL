CREATE TABLE [dbo].[ConsultantResource] (
    [ConsultantResourceID]    INT              IDENTITY (1, 1) NOT NULL,
    [DisplayName]             VARCHAR (100)    NULL,
    [FileName]                VARCHAR (200)    NULL,
    [FileLink]                VARCHAR (250)    NULL,
    [ConsultantType]          INT              NULL,
    [Employmenttype]          INT              NULL,
    [Year]                    INT              NULL,
    [IsShowInBenefitsDetails] BIT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL
);


GO

