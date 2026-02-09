

CREATE PROCEDURE [Beta_usp_Get_ClientChecks_For_OfferAccepted]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 01/29/2019
	-- Description	: Get All Record by Client Check and Offer accepted
	--Parameters	: Exec [Beta_usp_Get_ClientChecks_For_OfferAccepted] 87, 3041,2,1
	-- =============================================
@ClientID INT = 0	
,@OfferAcceptedID INT = 0
,@ClientDivisionID INT = 0	
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		;WITH tmp AS (
		SELECT	cm.ClientName
			,ChkM.Checks
			,ccs.Summary
			,TOC.TOCSummary
			,toc.TypeOfCheck
			,ccs.BackgroundAgency
			,ccs.IsESignAcceptable
			,ccs.IMPComplianceNotes
			,ccs.ClientCheckID
			,CCs.ClientDivisionID
			,CD.DivisionTypeText
		FROM ClientChecks CCs WITH (NOLOCK)
			INNER JOIN CheckMaster ChkM WITH (NOLOCK)ON chkm.CheckID=CCs.CheckID
			INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID=CCs.ClientID
			LEFT JOIN TypesOfChecks TOC WITH (NOLOCK)ON TOC.ClientCheckID=CCs.ClientCheckID
			LEFT JOIN ClientDivision CD WITH (NOLOCK)ON CD.ClientDivisionID = CCs.ClientDivisionID						
		WHERE CM.CompanyID=@CompanyID AND cm.ClientID= @ClientID AND 
			(((@ClientDivisionID IS NULL OR @ClientDivisionID = 0) AND 1=1)
			OR
			(@ClientDivisionID IS NOT NULL AND @ClientDivisionID > 0) 
			AND  (ccs.ClientDivisionID IS NULL OR ccs.ClientDivisionID = @ClientDivisionID)) 
			)
		SELECT ccs.ClientName
			,ccs.Checks
			,ccs.Summary
			,ccs.TOCSummary
			,ccs.TypeOfCheck
			,ccs.BackgroundAgency
			,ccs.IsESignAcceptable
			,ccs.IMPComplianceNotes
			,ccs.ClientCheckID
			,IsChecked
			,UserComment
			,UCCs.UserClientCheckID			
			,UCCs.ClientCheckID
			,UCCs.OfferAcceptedID		
			,UCCs.CreatedBy
			,UCCs.CreatedDate
			,UCCs.ModifiedBy
			,UCCs.ModifiedDate	
			,ccs.ClientDivisionID
			,ccs.DivisionTypeText
		FROM tmp ccs			
		LEFT JOIN UserClientChecks UCCs WITH (NOLOCK) 
			ON UCCs.ClientCheckID=ccs.ClientCheckID
		AND UCCs.OfferAcceptedID = @OfferAcceptedID
			AND UCCs.CompanyID=@CompanyID 
		OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

