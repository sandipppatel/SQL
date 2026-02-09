
CREATE PROCEDURE [usp_GetAll_ClientInvoiceConfig]
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 03-OCT-2018
-- Description	: Get All Record of ClientInvoiceConfig
--Parameters	: Exec [Usp_GetAll_ClientInvoiceConfig] 
-- =============================================
@PageNo   INT = 1,
@PageSize INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PageSize = 0)
                 BEGIN
                     SELECT @PageSize = COUNT(0)
                     FROM CandidateEffectiveBillRate WITH (NOLOCK);
                 END;
             DECLARE @firstRecord INT;

             --SET @firstRecord = (@pageNo - 1) * @pageSize		  

             SELECT ClientInvoiceConfigMasterID
					,ClientID
					,FCM.ClientName
					,ITM.TermTypeText
					,TermsDays
					,IDM.DiscountTypeText
					,DiscountPercentage
					,CICM.CreatedBy					
					,CICM.CompanyID
					,CICM.IsPreApplied
					,COUNT(0) OVER() TotalCount
			 FROM ClientInvoiceConfigMaster CICM WITH(NOLOCK)
			 Inner Join FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = CICM.ClientID
			 Inner Join InvoiceTermMaster ITM WITH(NOLOCK) ON ITM.InvoiceTermID = CICM.InvoiceTermID
			 Inner Join InvoiceDiscountMaster IDM WITH(NOLOCK) ON IDM.InvoiceDiscountID = CICM.InvoiceDiscountID
			 Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = CICM.CreatedBy
			 ORDER BY CICM.ClientInvoiceConfigMasterID DESC


             --Offset @firstRecord rows
             --FETCH NEXT @pageSize rows ONLY
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

