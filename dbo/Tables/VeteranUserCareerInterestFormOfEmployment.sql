CREATE TABLE [dbo].[VeteranUserCareerInterestFormOfEmployment] (
    [VeteranUserCareerInterestFormOfEmploymentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserCareerInterestID]                 INT              NOT NULL,
    [JobTypeID]                                   INT              NULL,
    [LinkID]                                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserCareerInterestFormOfEmployment] PRIMARY KEY CLUSTERED ([VeteranUserCareerInterestFormOfEmploymentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserCareerInterestFormOfEmployment_JobTypeMaster] FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID]),
    CONSTRAINT [FK_VeteranUserCareerInterestFormOfEmployment_VeteranUserCareerInterest] FOREIGN KEY ([VeteranUserCareerInterestID]) REFERENCES [dbo].[VeteranUserCareerInterest] ([VeteranUserCareerInterestID])
);


GO

