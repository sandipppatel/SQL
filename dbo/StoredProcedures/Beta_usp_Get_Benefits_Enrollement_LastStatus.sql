CREATE PROCEDURE [Beta_usp_Get_Benefits_Enrollement_LastStatus]
--Author		: Haresh Kyada
--Updated On	: 09/20/2021
--Description	: get the status of the email who send last email
--Parameters	: Exec [Beta_usp_Get_Benefits_Enrollement_LastStatus]  11431920
( @SelectionID INT = NULL)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @GeneralText varchar(500)=NULL
			SELECT TOP 1
			@GeneralText='Benefit enrollment email sent by '+ Um.DisplayUserName+ ' on '+format(EmailSentDate,'MM/dd/yyyy hh:mm:tt') 
		FROM Selection S WITH(NOLOCK)
			LEFT JOIN EmailtoCandidate ETC WITH(NOLOCK)
				ON ETC.RequirementID=S.RequirementID AND ETC.EmailSentTypeID=15 --Benefit Enrollment Email
			inner JOIN EmailtoCandidateTxn eTxn WITH(NOLOCK)
				ON eTxn.EmailToCandidateID=ETC.EmailToCandidateID AND eTxn.CandidateID=S.CandidateID
			LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID=ETC.UserID
		WHERE S.SelectionID=@SelectionID
		ORDER BY ETC.EmailSentDate  DESC
		
		if(@GeneralText IS NULL)
			BEGIN
			SELECT 'Benefits enrollment email not sent.' as GeneralText
			END
		ELSE
			SELECT @GeneralText as GeneralText
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

