


CREATE PROCEDURE [usp_SC_Delete_CaseManagementClient]
	-- =============================================
	-- Author		: Kunal Adhikari	
	-- Create date	: 08-05-2024 
	-- Update date	:
	-- Description	: DELETE CaseManagementClient and Related Master Tables .
 -- EXEC [usp_SC_Delete_CaseManagementClient] 18
	-- =============================================
	-- Add the parameters for the stored procedure here		
	@ClientID INT = 0
	AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from being returned
		SET NOCOUNT ON

					---------[CaseManagementRequestTypeControlScreen]   --There is no data n this table 
			DELETE FROM CaseManagementRequestTypeControlScreen
			WHERE RequestTypeControlScreenID IN(
			SELECT CMRTTCS.RequestTypeControlScreenID 
			FROM [CaseManagementRequestTypeControlScreen] CMRTTCS WITH(NOLOCK)
			INNER JOIN [CaseManagementRequestTypeControl] CRTC WITH(NOLOCK) ON CMRTTCS.RequestTypeControlID=CRTC.RequestTypeControlID
			INNER JOIN CaseManagementRequestTypeTitle CMRTT WITH(NOLOCK) ON CRTC.RequestTypeTitleID=CMRTT.RequestTypeTitleID
			INNER JOIN CaseManagementRequestType CMRT WITH(NOLOCK) ON CMRT.RequestTypeID=CMRTT.RequestTypeID
			WHERE CMRT.Clientid=@ClientID)
			--AND CML.CaseManagementTicketCategoryMasterID=1

			----------------------- Delete  data in table CaseManagementRequestTypeControl

			DELETE FROM [CaseManagementRequestTypeControl] 
			WHERE RequestTypeControlID IN(
			SELECT CRTC.RequestTypeControlID
			FROM [CaseManagementRequestTypeControl] CRTC WITH(NOLOCK)
			INNER JOIN CaseManagementRequestTypeTitle CMRTT WITH(NOLOCK) ON CRTC.RequestTypeTitleID=CMRTT.RequestTypeTitleID
			INNER JOIN CaseManagementRequestType CMRT WITH(NOLOCK) ON CMRT.RequestTypeID=CMRTT.RequestTypeID
			WHERE CMRT.Clientid = @Clientid)
			--AND CML.CaseManagementTicketCategoryMasterID=1;

			---------------------- delete data in table CaseManagementRequestTypeTitle
			DELETE FROM [CaseManagementRequestTypeTitle]
			WHERE RequestTypeTitleID IN(
			SELECT CRTT.RequestTypeTitleID
			FROM CaseManagementRequestTypeTitle CRTT WITH(NOLOCK)
			INNER JOIN CaseManagementRequestType CMRT WITH(NOLOCK) ON CMRT.RequestTypeID=CRTT.RequestTypeID
			WHERE CMRT.Clientid=@ClientID
			)
			--AND CML.CaseManagementTicketCategoryMasterID=1;

		    ---------------------- delete data in table CaseManagementRequestType

            DELETE FROM CaseManagementRequestType --WITH(NOLOCK)
		    WHERE ClientID=@ClientID

		    -------------Delete Data from  CaseManagementMasterList
			DELETE FROM CaseManagementMasterList 
			WHERE Clientid=@ClientID --AND CaseManagementTicketCategoryMasterID=1

			-------------Delete Data from  CaseManagementClient
			DELETE FROM CaseManagementClient
			WHERE Clientid=@ClientID
END TRY

	BEGIN CATCH
		-- Error handling
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

