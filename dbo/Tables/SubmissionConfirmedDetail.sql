CREATE TABLE [dbo].[SubmissionConfirmedDetail] (
    [SubmissionConfirmedDetailID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SelectionID]                   INT              NOT NULL,
    [JoiningTimeText]               VARCHAR (500)    NULL,
    [IsConfirmationReceived]        BIT              DEFAULT ((0)) NOT NULL,
    [ConfRcvDetail]                 VARCHAR (500)    NULL,
    [IsReferenceReceived]           BIT              DEFAULT ((0)) NOT NULL,
    [RefRcvDetail]                  VARCHAR (500)    NULL,
    [Nationality]                   VARCHAR (100)    NULL,
    [IsCrimeAdmitted]               BIT              DEFAULT ((0)) NOT NULL,
    [CrimeDetail]                   VARCHAR (500)    NULL,
    [ReasonForChange]               VARCHAR (1000)   NULL,
    [IsSubmittedIn3MonthsForClient] BIT              DEFAULT ((0)) NOT NULL,
    [SubmissionDetail]              VARCHAR (1000)   NULL,
    [IsGraduate]                    BIT              DEFAULT ((0)) NOT NULL,
    [EducationDetail]               VARCHAR (500)    NULL,
    [CanProvideEducationProof]      BIT              DEFAULT ((0)) NOT NULL,
    [AnyOtherInterviewOrJobOffer]   VARCHAR (1000)   NULL,
    [Transportation]                VARCHAR (500)    NULL,
    [DeviceConfirmation]            VARCHAR (500)    NULL,
    [DressCode]                     VARCHAR (500)    NULL,
    [ManufacturingEnvironment]      VARCHAR (500)    NULL,
    [Attendance]                    VARCHAR (500)    NULL,
    [Keypoints]                     VARCHAR (500)    NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_SubmissionConfirmedDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionConfirmedDetail] PRIMARY KEY CLUSTERED ([SubmissionConfirmedDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionConfirmedDetail_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionConfirmedDetail_SelectionID]
    ON [dbo].[SubmissionConfirmedDetail]([SelectionID] ASC)
    INCLUDE([SubmissionConfirmedDetailID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

