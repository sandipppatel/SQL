CREATE TABLE [dbo].[SubmissionConfirmedDetailLog] (
    [SubmissionConfirmedDetailLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SubmissionConfirmedDetailID]    INT              NULL,
    [SelectionID]                    INT              NULL,
    [JoiningTimeText]                VARCHAR (500)    NULL,
    [IsConfirmationReceived]         BIT              NULL,
    [ConfRcvDetail]                  VARCHAR (500)    NULL,
    [IsReferenceReceived]            BIT              NULL,
    [RefRcvDetail]                   VARCHAR (500)    NULL,
    [Nationality]                    VARCHAR (100)    NULL,
    [IsCrimeAdmitted]                BIT              NULL,
    [CrimeDetail]                    VARCHAR (500)    NULL,
    [ReasonForChange]                VARCHAR (1000)   NULL,
    [IsSubmittedIn3MonthsForClient]  BIT              NULL,
    [SubmissionDetail]               VARCHAR (1000)   NULL,
    [IsGraduate]                     BIT              NULL,
    [EducationDetail]                VARCHAR (500)    NULL,
    [CanProvideEducationProof]       BIT              NULL,
    [AnyOtherInterviewOrJobOffer]    VARCHAR (1000)   NULL,
    [Transportation]                 VARCHAR (500)    NULL,
    [DeviceConfirmation]             VARCHAR (500)    NULL,
    [DressCode]                      VARCHAR (500)    NULL,
    [ManufacturingEnvironment]       VARCHAR (500)    NULL,
    [Attendance]                     VARCHAR (500)    NULL,
    [Keypoints]                      VARCHAR (500)    NULL,
    [CompanyID]                      TINYINT          NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionConfirmedDetailLog] PRIMARY KEY CLUSTERED ([SubmissionConfirmedDetailLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

