CREATE TABLE [dbo].[AMOfferAcceptedLevelChecklist] (
    [AMOfferAcceptedLevelChecklistID]   INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]                       INT              NULL,
    [Offermade]                         BIT              NULL,
    [OfferAcceptedtoclientviaemail]     BIT              NULL,
    [OADiscussedClient]                 BIT              NULL,
    [OADiscussedJobDetail]              BIT              NULL,
    [OAVerifiedSkills]                  BIT              NULL,
    [OAVerifiedEducation]               BIT              NULL,
    [OAVerifiedRate]                    BIT              NULL,
    [OAVerifiedpositionstype]           BIT              NULL,
    [OAClientParticularaboutattendance] BIT              NULL,
    [ISOAWhatExpectNext]                INT              NULL,
    [ISOAConcierge]                     INT              NULL,
    [ISOAChildconcierge]                INT              NULL,
    [CreatedBy]                         INT              NULL,
    [CreateDate]                        DATETIME         NULL,
    [ModifiedBy]                        INT              NULL,
    [ModifiedDate]                      DATETIME         NULL,
    [CompanyID]                         TINYINT          NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AMOfferAcceptedLevelChecklist] PRIMARY KEY CLUSTERED ([AMOfferAcceptedLevelChecklistID] ASC) WITH (FILLFACTOR = 90)
);


GO

