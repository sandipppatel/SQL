

CREATE PROCEDURE [Usp_HRHome_Count]
/*
Author		: Nikita
Created On	: 11/12/2015
Description	: Hr Home Count...............
Parameters	:
			EXEC  [dbo].[Usp_HRHome_Count]
Updated By	: Sandip Patel. as per vipulbhai Mail, Regarding Filteration...					
*/
	@ClientAccountTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @ClientAccountTypeID<>0 AND @ClientAccountTypeID IS NOT NULL
			BEGIN
				SELECT     
				   count(CASE ss.ActionID
						  WHEN 5
						  THEN ss.ActionID
						  END) AS 'Interview',
				   count(CASE ss.ActionID
						  WHEN 6
						  THEN ss.ActionID
						  END) AS 'OfferReceived',
				   count(CASE ss.ActionID
						  WHEN 7
						  THEN ss.ActionID
						  END) AS 'OfferAccepted'
               
				from SingleSelection ss WITH(NOLOCK)
					inner join Selection s WITH(NOLOCK) on s.SelectionID=ss.SelectionID
					inner join MultipleSelection ms WITH(NOLOCK) on ms.SelectionID=ss.SelectionID and ms.ActionTaken=ss.ActionID
					--where ms.ActionTakenDate >= DATEADD(month, -3, GETDATE())
					inner join RequirementMaster rm WITH(NOLOCK) on rm.RequirementID=s.RequirementID
					inner join ClientMaster clm WITH(NOLOCK) on rm.ClientID=clm.ClientID
					where 
						 clm.ClientAccountTypeID=@ClientAccountTypeID 

			END 
		ELSE
			BEGIN
				SELECT     
				   count(CASE ss.ActionID
						  WHEN 5
						  THEN ss.ActionID
						  END) AS 'Interview',
				   count(CASE ss.ActionID
						  WHEN 6
						  THEN ss.ActionID
						  END) AS 'OfferReceived',
				   count(CASE ss.ActionID
						  WHEN 7
						  THEN ss.ActionID
						  END) AS 'OfferAccepted'
               
				from SingleSelection ss WITH(NOLOCK)
					inner join Selection s WITH(NOLOCK) on s.SelectionID=ss.SelectionID
					inner join MultipleSelection ms WITH(NOLOCK) on ms.SelectionID=ss.SelectionID and ms.ActionTaken=ss.ActionID
					--where ms.ActionTakenDate >= DATEADD(month, -3, GETDATE())
					inner join RequirementMaster rm WITH(NOLOCK) on rm.RequirementID=s.RequirementID
					inner join ClientMaster clm WITH(NOLOCK) on rm.ClientID=clm.ClientID
				END
			
			
			
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

