CREATE TABLE [dbo].[VeteranUserFormalMilitarySchool] (
    [VeteranUserFormalMilitarySchoolID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserMilitaryServiceID]      INT              NOT NULL,
    [SchoolName]                        VARCHAR (150)    NULL,
    [HonorID]                           INT              NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserFormalMilitarySchool] PRIMARY KEY CLUSTERED ([VeteranUserFormalMilitarySchoolID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserFormalMilitarySchool_VeteranUserMilitaryService] FOREIGN KEY ([VeteranUserMilitaryServiceID]) REFERENCES [dbo].[VeteranUserMilitaryService] ([VeteranUserMilitaryServiceID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-yes , 2-no', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranUserFormalMilitarySchool', @level2type = N'COLUMN', @level2name = N'HonorID';


GO

