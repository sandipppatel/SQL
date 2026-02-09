

CREATE PROCEDURE [Beta_usp_Get_Feedback]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 27-Jan-16
	-- Description	: Feedback for individual FeedBackID
	-- Parameters	: Exec [Usp_Get_Feedback] @FeedBackID=1
	-- =============================================
	@FeedBackID INT = 0
AS
BEGIN
	
		      BEGIN TRY
            SET NOCOUNT ON;

            SELECT 
                   
                   Feedback.FeedBackID
                  ,Feedback.CreatedBy
                  ,CreateDate =convert(varchar(20),Feedback.CreateDate,101)
                  ,Feedback.Description
                  --,CASE WHEN Feedback.FeedbackTypeID = 2 THEN Feedback.FeedbackStatusID ELSE Feedback.FeedbackStatusID END AS FeedbackStatusID			   
			   ,Feedback.FeedbackStatusID AS FeedbackStatusID
                  ,Feedback.FeedbackTypeID
                  ,Feedback.SeverityTypeID
                  ,Feedback.Reason
                  ,Feedback.Implicationofnoaction
                  ,FeedbackStatus = (Select FeedbackStatus FROM FeedbackStatus WHERE FeedbackStatusID = Feedback.FeedbackStatusID)
                  ,SeverityTypeMaster.SeverityType
                  ,FeedbackTypeMaster.FeedbackTypeText			   
            FROM Feedback WITH (NOLOCK)
		  
            left join RiskAnalysis with(nolock) on Feedback.FeedbackID=RiskAnalysis.FeedbackID

            left join FeedbackStatus  WITH(NOLOCK) on FeedbackStatus.FeedbackStatusID=RiskAnalysis.FeedbackStatusID
            
            left join SeverityTypeMaster  WITH(NOLOCK) on SeverityTypeMaster.SeverityTypeID=Feedback.SeverityTypeID
            
            left join FeedbackTypeMaster  WITH(NOLOCK) on FeedbackTypeMaster.FeedbackTypeID =Feedback.FeedbackTypeID

            WHERE  Feedback.FeedBackID = @FeedBackID
            
            select  
			 FeedbackByAnotherUser.FeedbackByAnotherUserID,
			 FeedbackByAnotherUser.FeedbackID,
			 FeedbackByAnotherUser. CreatedDate,
			 FeedbackByAnotherUser.CreatedBy,
			 UserMaster.DisplayUserName,
			 FeedbackByAnotherUser.YourComment 
		  from FeedbackByAnotherUser with(nolock) 
			 inner join UserMaster with(nolock) on UserMaster.UserID=FeedbackByAnotherUser.CreatedBy
            WHERE  FeedbackByAnotherUser.FeedBackID = @FeedBackID
           

		  select FeedbackFileTxnID
					,FeedbackID
					,[FileName]
					,FileType
					,FileExtension
					,FileContent
					,FileUploadedDate
			from FeedbackFileTxn with(nolock) where FeedbackFileTxn.FeedbackID=@FeedBackID

      END TRY

      BEGIN CATCH
            EXEC dbo.Usperrorhandling
      END CATCH;
END

GO

