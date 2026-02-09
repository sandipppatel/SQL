CREATE PROCEDURE [Beta_Usp_Career_GetAll_CampaignSentEmails]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 29th Sep 2020
-- Description	: Get All Record of dbo.CampaignEmailSentMaster by CampaignID
--Parameters	: Exec [Beta_Usp_Career_GetAll_CampaignSentEmails] 2,10,4
-- =============================================

@PageNo           INT      = 1,
@PageSize         INT      = 10,
@CampaignID       TINYINT  = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FirstRec INT;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;


                  SELECT CM.CampaignID,
                         CM.CampaignName,
						 CESM.EmailTo,
                         CESM.EmailSubject,
						 CESM.SentDate,
                         --SM.SenderID,
                         CSM.CampaignStatusID,
                         CSM.CampaignStatusName,
						 CESM.CampaignEmailSentID,
						 COUNT(0) OVER() AS TotalCount
                  FROM CampaignEmailSentMaster CESM WITH (NOLOCK)
				  INNER JOIN CampaignSentTxn CST WITH (NOLOCK) ON CST.CampaignSentTxnID = CESM.CampaignSentTxnID
				  --INNER JOIN SenderMaster SM WITH (NOLOCK) ON SM.SenderID = CESM.SentBy
				  INNER JOIN CampaignMaster CM WITH (NOLOCK) ON CM.CampaignID = CST.CampaignID 
				   OUTER APPLY
                      (
                          SELECT TOP (1) UM.DisplayUserName,
                                         CAL.ModifiedDate,
                                         CAL.ModifiedBy,
                                         CAL.CampaignID,
                                         CampaignStatusID
                          FROM CampaignActivityLog CAL WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = CAL.ModifiedBy
                          WHERE CAL.CampaignID = CM.CampaignID
                          ORDER BY CAL.ModifiedDate DESC
                      ) X INNER JOIN CampaignStatusMaster CSM WITH (NOLOCK) ON CSM.CampaignStatusID = X.CampaignStatusID
                  WHERE CST.CampaignID = @CampaignID
				  ORDER BY CESM.SentDate DESC
                  OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                  OPTION(RECOMPILE);

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

