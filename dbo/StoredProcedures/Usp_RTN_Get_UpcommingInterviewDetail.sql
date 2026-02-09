


CREATE PROCEDURE [Usp_RTN_Get_UpcommingInterviewDetail]
-- =============================================
-- Author:		Sandip Patel
-- Create date:	 25/10/2018
-- Description:	 Get Upcomming Interview detail By passing CandidateID.
-- Parameters:	 EXEC [dbo].[Usp_RTN_Get_UpcommingInterviewDetail]1242384, 46064    
-- =============================================
-- Add the parameters for the stored procedure her
@CandidateID   INT = 0,
@RequirementID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
	        DECLARE @ProfileSiteURL VARCHAR(200)= NULL;
             SELECT @ProfileSiteURL = URLName
             FROM WebsiteURL  WITH(NOLOCK)
             WHERE URLID = 2;


		  IF @RequirementID > 0 and @CandidateID > 0
		  BEGIN

             ;WITH INTReminder
                  AS (SELECT RM.RequirementID,
                             JTM.JobTitleText,
                             AM.Address1,
                             CONCAT(zm.CityName, ', ', zm.StateShortName, ' ', zm.ZIPCode) RequirementLocation,
                             IM.InterviewDateTime,
                             s.CandidateID
                      FROM MultipleSelection ms WITH (NOLOCK)
                           INNER JOIN SingleSelection ss WITH (NOLOCK) ON ms.SelectionID = ss.SelectionID
                           INNER JOIN InterviewTXN IT WITH (NOLOCK) ON IT.MultipleSelectionID = Ms.MultipleSelectionID
                           INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = it.InterviewID --inner join InterviewDetail ID with(Nolock) on ID.InterviewID = im.InterviewID
                           INNER JOIN Selection s WITH (NOLOCK) ON S.SelectionID = ss.SelectionID
                           INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
                           INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
                           INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = RL.AddressID
                           INNER JOIN vw_ZIPCodeMasterDetail ZM WITH (NOLOCK) ON Zm.ZIPCodeID = am.ZIPCodeID
                           INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                      WHERE ActionTaken = 5
                            AND ss.ActionID = 5
                            AND IM.InterviewResultID = 1
                            AND IM.InterviewAppeal = 2
                            AND IM.InterviewDateTime > GETDATE()
                            AND S.CandidateID = @CandidateID
                            AND S.RequirementID = @RequirementID)
                  SELECT  Distinct 
				    --IR.RequirementID,
        --                 IR.JobTitleText,
        --                 IR.Address1,
        --                 IR.RequirementLocation,
        --                 IR.InterviewDateTime,
        --                 ETC.EmailSubject,
        --                 ETC.EmailBody,
                         ISNULL(ETCA.AttachmentName,'') AttachmentName,
                         CASE WHEN ETCA.AttachmentName IS NULL THEN NULL ELSE ETCA.AttachedDocument END  AttachedDocument,
                         ISNULL(ETCA.DocumentExtension,'') DocumentExtension,
                         ISNULL(ETCA.DocumentType,'') DocumentType,
                          CONVERT( VARCHAR(200), @ProfileSiteURL) + RTRIM(LTRIM(STR(ETCA.EmailToCandidateAttachmentID))) [AttachmentURL]

                  FROM INTReminder IR
                       LEFT JOIN EmailToCandidate ETC WITH (NOLOCK) ON ETC.RequirementID = IR.RequirementID
                       INNER JOIN EmailToCandidateTxn ETCT WITH (NOLOCK) ON ETC.EmailToCandidateID = ETCT.EmailToCandidateID
                                                                            AND ETCT.CandidateID = IR.CandidateID
                       LEFT JOIN EmailToCandidateAttachment ETCA WITH (NOLOCK) ON ETCA.EmailToCandidateID = ETC.EmailToCandidateID
                  WHERE ETC.EmailSentTypeID = 3
                  --ORDER BY ETC.EmailSentDate DESC;
			END
			ELSE
			BEGIN
			 SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
			END
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
		    SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0, 215);
         END CATCH;
     END;

GO

