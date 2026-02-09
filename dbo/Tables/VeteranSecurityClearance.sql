CREATE TABLE [dbo].[VeteranSecurityClearance] (
    [VeteranceSecurityClearanceID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserPastCivilianEmploymentID_OLD] INT              NULL,
    [SecurityClearanceLevelID]                INT              NULL,
    [SecurityTopSecretID]                     INT              NULL,
    [SecurityStatusClearanceID]               INT              NULL,
    [StatusActiveORCurrentDate]               VARCHAR (20)     NULL,
    [StatusExpiryDate]                        VARCHAR (20)     NULL,
    [UserID]                                  INT              NULL,
    [LinkID]                                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranSecurityClearance] PRIMARY KEY CLUSTERED ([VeteranceSecurityClearanceID] ASC) WITH (FILLFACTOR = 90)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-Active ,2-Current ,3 -Expired', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranSecurityClearance', @level2type = N'COLUMN', @level2name = N'SecurityStatusClearanceID';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-Confidential , 2-Secret, 3-Top Secret', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'VeteranSecurityClearance', @level2type = N'COLUMN', @level2name = N'SecurityTopSecretID';


GO

