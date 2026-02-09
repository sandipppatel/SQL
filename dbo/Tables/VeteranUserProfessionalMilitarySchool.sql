CREATE TABLE [dbo].[VeteranUserProfessionalMilitarySchool] (
    [VeteranUserProfessionalMilitarySchoolID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserMilitaryServiceID]            INT              NOT NULL,
    [CourseName]                              VARCHAR (150)    NULL,
    [LinkID]                                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserProfessionalMilitarySchool] PRIMARY KEY CLUSTERED ([VeteranUserProfessionalMilitarySchoolID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserProfessionalMilitarySchool_VeteranUserMilitaryService] FOREIGN KEY ([VeteranUserMilitaryServiceID]) REFERENCES [dbo].[VeteranUserMilitaryService] ([VeteranUserMilitaryServiceID])
);


GO

